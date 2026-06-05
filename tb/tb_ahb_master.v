// ============================================================================
// File Name: tb_ahb_master.v
// Module: tb_ahb_master
// Description: Unified testbench for verifying AHB Master and Slave modules.
// ============================================================================

module tb_ahb_master();

    // Clock and Reset
    reg clk;
    reg rst;

    // Master User Input Signals
    reg [31:0] data_top;
    reg write_top;
    reg wrap_enb;
    reg enb;
    reg [31:0] addr_top;
    reg [3:0]  beat_length;

    // Interconnect/AHB Signals
    wire [31:0] HADDR;
    wire HWRITE;
    wire [2:0]  HSIZE;
    wire [2:0]  HBURST;
    wire [1:0]  HTRANS;
    wire [31:0] HWDATA;
    wire hready;
    wire hresp;
    wire [31:0] hrdata;
    
    // FIFO Signals
    wire fifo_empty;
    wire fifo_full;

    // ---------------------------------------------------------
    // Waveform Dumping
    // ---------------------------------------------------------
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ahb_master);
    end

    // ---------------------------------------------------------
    // DUT 1: AHB Master 
    // TO TEST WRAP: Change "master_ahb_incr" to "master_ahb_wrap" below.
    // ---------------------------------------------------------
    master_ahb_incr dut1 (
        .CLK_MASTER(clk),
        .RESET_MASTER(rst),
        .HREADY(hready),
        .HRDATA(hrdata),
        
        .data_top(data_top),
        .write_top(write_top),
        .beat_length(beat_length), // Ignored if testing wrap module
        .enb(enb),
        .addr_top(addr_top),
        
        .HADDR(HADDR),
        .HWRITE(HWRITE),
        .HSIZE(HSIZE),
        .HBURST(HBURST), 
        .HTRANS(HTRANS), 
        .HWDATA(HWDATA),
        
        .fifo_empty(fifo_empty),
        .fifo_full(fifo_full)
    );

    // ---------------------------------------------------------
    // DUT 2: AHB Slave
    // ---------------------------------------------------------
    slave_ahb_memory dut2 (
        .CLK(clk), .RESET(rst), .HADDR(HADDR), .HWRITE(HWRITE),
        .HSIZE(HSIZE), .HBURST(HBURST), .HTRANS(HTRANS), .HWDATA(HWDATA),
        .HREADY(hready), .HRESP(hresp), .HRDATA(hrdata)
    );

    // Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // Test Sequence
    initial begin
        // 1. Initialize
        rst = 1; write_top = 0; enb = 0; wrap_enb = 0; 
        beat_length = 0; addr_top = 32'h0000_0000; data_top = 32'h0000_0000;

        // 2. Release Reset
        #15; 
        rst = 0;

        @(posedge clk);

        // 3. Load FIFO
        if (!fifo_full) begin
            write_top = 1; 
            data_top = 32'hAAAA_1111; @(posedge clk);
            data_top = 32'hBBBB_2222; @(posedge clk);
            data_top = 32'hCCCC_3333; @(posedge clk);
            data_top = 32'hDDDD_4444; @(posedge clk);
            write_top = 0; 
        end

        // 4. Trigger the AHB transfer on the bus
        @(posedge clk);
        
        // TO TEST WRAP: Change addr_top to 32'h0000_0008 or 32'h0000_000C
        addr_top = 32'h0000_0000; 
        
        beat_length = 4;
        wrap_enb = 0;
        enb = 1; 
        write_top = 1;

        // Pull enable low so it doesn't loop infinitely
        @(posedge clk);
        enb = 0;

        // 5. Let the simulation run to observe the burst
        #100;
        $finish; 
    end

endmodule