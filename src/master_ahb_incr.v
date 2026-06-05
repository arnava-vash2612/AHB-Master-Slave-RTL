// ============================================================================
// File Name: master_ahb_incr.v
// Module: master_ahb_incr
// Description: AHB Master handling single transfers and INCR4 bursts.
// ============================================================================

module master_ahb_incr (
    input CLK_MASTER,
    input RESET_MASTER,
    input HREADY,
    input [31:0] HRDATA,
    
    output [31:0] HADDR,
    output reg HWRITE,
    output reg [2:0] HSIZE,
    output reg [2:0] HBURST,
    output reg [1:0] HTRANS,
    output reg [31:0] HWDATA,

    input [31:0] data_top,
    input write_top,
    input [3:0] beat_length,
    input enb,
    input [31:0] addr_top,
    
    output fifo_empty, 
    output fifo_full
);
    reg [2:0] present_state, next_state;
    reg [31:0] addr_internal;
    reg [3:0] count;
    reg [3:0] wr_ptr, rd_ptr;
    reg [31:0] mem [14:0];
    integer i;

    parameter IDLE                = 3'b000;
    parameter WRITE_STATE_ADDRESS = 3'b001;
    parameter WRITE_STATE_DATA    = 3'b100;

    assign fifo_empty = (wr_ptr == rd_ptr);
    assign fifo_full  = (wr_ptr + 1 == rd_ptr);
    assign HADDR      = addr_internal;

    always @(posedge CLK_MASTER) begin 
        if (RESET_MASTER) begin 
            for (i = 0; i < 15; i = i + 1) mem[i] <= 32'b0;
            wr_ptr <= 4'b0;
            rd_ptr <= 4'b0;
            count <= 4'b0;
            addr_internal <= 32'b0;
        end else begin 
            if (write_top && !fifo_full) begin 
                mem[wr_ptr] <= data_top;
                wr_ptr <= wr_ptr + 1'b1;
            end
            if (present_state == IDLE && enb) begin
                addr_internal <= addr_top;
                count <= 4'b0;
            end
            if (present_state == WRITE_STATE_DATA && HREADY) begin 
                count <= count + 1'b1;
                rd_ptr <= rd_ptr + 1'b1;
                if (beat_length == 4) addr_internal <= addr_internal + 4; 
            end
        end
    end

    always @(posedge CLK_MASTER) begin
        if (RESET_MASTER) present_state <= IDLE;
        else present_state <= next_state;
    end

    always @(*) begin
        next_state = present_state;
        HSIZE  = 3'b010; HBURST = 3'b000; HTRANS = 2'b00; 
        HWRITE = 1'b0;   HWDATA = 32'bx;

        case (present_state)
            IDLE: begin
                HTRANS = 2'b00;
                if (enb && write_top && (beat_length == 1 || beat_length == 4)) 
                    next_state = WRITE_STATE_ADDRESS;
            end
            WRITE_STATE_ADDRESS: begin 
                HWRITE = 1'b1;
                if (beat_length == 1) begin HBURST = 3'b000; HTRANS = 2'b10; end 
                else if (beat_length == 4) begin HBURST = 3'b011; HTRANS = 2'b10; end
                next_state = WRITE_STATE_DATA;
            end
            WRITE_STATE_DATA: begin 
                HWRITE = 1'b1;
                if (beat_length == 1) begin
                    HBURST = 3'b000; HTRANS = 2'b00; HWDATA = mem[rd_ptr];
                    if (HREADY) next_state = IDLE;
                end else if (beat_length == 4) begin
                    HBURST = 3'b011; HTRANS = 2'b11; HWDATA = mem[rd_ptr];
                    if (HREADY) begin
                        if (count == 3) next_state = IDLE;
                        else next_state = WRITE_STATE_DATA;
                    end
                end
            end
            default: next_state = IDLE;
        endcase
    end
endmodule