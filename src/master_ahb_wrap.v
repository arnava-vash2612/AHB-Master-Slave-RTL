// ============================================================================
// File Name: master_ahb_wrap.v
// Module: master_ahb_wrap
// Description: AHB Master handling 4-beat wrapping bursts (WRAP4).
// ============================================================================

module master_ahb_wrap (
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
    input enb,
    input [31:0] addr_top, 
    
    output fifo_empty, 
    output fifo_full
);
    reg [2:0] present_state, next_state;
    reg [31:0] addr_internal;
    reg [3:0] count;
    reg [31:0] wrap_base;
    reg [3:0] wr_ptr, rd_ptr;
    reg [31:0] mem [14:0];
    integer i;

    parameter IDLE = 3'b000, WRITE_STATE_ADDRESS = 3'b001, WRITE_STATE_DATA = 3'b100;

    assign fifo_empty = (wr_ptr == rd_ptr);
    assign fifo_full  = (wr_ptr + 1 == rd_ptr);
    assign HADDR      = addr_internal;

    always @(posedge CLK_MASTER) begin 
        if (RESET_MASTER) begin 
            for (i = 0; i < 15; i = i + 1) mem[i] <= 32'b0;
            wr_ptr <= 4'b0; rd_ptr <= 4'b0; count <= 4'b0; addr_internal <= 32'b0; wrap_base <= 32'b0;
        end else begin 
            if (write_top && !fifo_full) begin 
                mem[wr_ptr] <= data_top; wr_ptr <= wr_ptr + 1'b1;
            end
            if (present_state == IDLE && enb) begin
                addr_internal <= addr_top; count <= 4'b0;
                wrap_base <= addr_top & ~(32'h0000_000F); // 16-byte boundary for WRAP4
            end
            if (present_state == WRITE_STATE_DATA && HREADY) begin 
                count <= count + 1'b1; rd_ptr <= rd_ptr + 1'b1;
                if ((addr_internal + 4) == (wrap_base + 16)) addr_internal <= wrap_base;
                else addr_internal <= addr_internal + 4; 
            end
        end
    end

    always @(posedge CLK_MASTER) begin
        if (RESET_MASTER) present_state <= IDLE;
        else present_state <= next_state;
    end

    always @(*) begin
        next_state = present_state;
        HSIZE = 3'b010; HBURST = 3'b010; HTRANS = 2'b00; HWRITE = 1'b0; HWDATA = 32'bx;
        case (present_state)
            IDLE: begin HTRANS = 2'b00; if (enb && write_top) next_state = WRITE_STATE_ADDRESS; end
            WRITE_STATE_ADDRESS: begin HWRITE = 1'b1; HBURST = 3'b010; HTRANS = 2'b10; next_state = WRITE_STATE_DATA; end
            WRITE_STATE_DATA: begin 
                HWRITE = 1'b1; HBURST = 3'b010; HTRANS = 2'b11; HWDATA = mem[rd_ptr];
                if (HREADY) begin
                    if (count == 3) next_state = IDLE;
                    else next_state = WRITE_STATE_DATA;
                end
            end
            default: next_state = IDLE;
        endcase
    end
endmodule