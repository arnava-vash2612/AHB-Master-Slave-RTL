// ============================================================================
// File Name: slave_ahb_memory.v
// Module: slave_ahb_memory
// Description: Zero wait-state AHB Slave Memory supporting basic pipelining.
// ============================================================================

module slave_ahb_memory(
    input CLK,
    input RESET,
    input [31:0] HADDR,
    input HWRITE,
    input [2:0] HSIZE,
    input [2:0] HBURST, 
    input [1:0] HTRANS,
    input [31:0] HWDATA,

    output reg HREADY,
    output reg HRESP,
    output reg [31:0] HRDATA
);
    parameter IDLE = 2'b00, BUSY = 2'b01, NONSEQ = 2'b10, SEQ = 2'b11;
    reg [31:0] memory [0:255]; 
    reg [31:0] addr_reg;
    reg        write_reg;
    reg        valid_data_phase;

    // 1. Address Phase
    always @(posedge CLK) begin
        if (RESET) begin
            addr_reg <= 32'b0; write_reg <= 1'b0; valid_data_phase <= 1'b0;
        end else if (HREADY) begin
            if (HTRANS == NONSEQ || HTRANS == SEQ) begin
                addr_reg <= HADDR; write_reg <= HWRITE; valid_data_phase <= 1'b1;
            end else valid_data_phase <= 1'b0;
        end
    end

    // 2. Data Phase (Read)
    always @(*) begin
        HREADY = 1'b1; HRESP = 1'b0; HRDATA = 32'b0;
        if (valid_data_phase && !write_reg) HRDATA = memory[addr_reg[9:2]]; 
    end

    // 3. Data Phase (Write)
    always @(posedge CLK) begin
        if (valid_data_phase && write_reg && HREADY) memory[addr_reg[9:2]] <= HWDATA; 
    end
endmodule