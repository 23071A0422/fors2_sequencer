`timescale 1ns / 1ps

module tb_top;

    // Inputs
    reg clk;
    reg rst;
    
    // Wishbone Master Signals
    reg wb_cyc;
    reg wb_stb;
    reg wb_we;
    reg [3:0] wb_adr;
    reg [31:0] wb_dat_i;
    wire [31:0] wb_dat_o;
    wire wb_ack;

    // CCD Outputs
    wire ccd_p1, ccd_p2, ccd_s1, ccd_s2, ccd_rg;
    wire status_led;

    // Instantiation
    top uut (
        .i_clk(clk),
        .i_rst(rst),
        .i_wb_cyc(wb_cyc),
        .i_wb_stb(wb_stb),
        .i_wb_we(wb_we),
        .i_wb_adr(wb_adr),
        .i_wb_dat(wb_dat_i),
        .o_wb_dat(wb_dat_o),
        .o_wb_ack(wb_ack),
        .o_ccd_p1(ccd_p1),
        .o_ccd_p2(ccd_p2),
        .o_ccd_s1(ccd_s1),
        .o_ccd_s2(ccd_s2),
        .o_ccd_rg(ccd_rg),
        .o_status_led(status_led)
    );

    // Clock Generation (50 MHz)
    always #10 clk = ~clk;

    // Wishbone Write Task
    task wb_write(input [3:0] adr, input [31:0] data);
        begin
            @(posedge clk);
            wb_adr = adr;
            wb_dat_i = data;
            wb_cyc = 1;
            wb_stb = 1;
            wb_we = 1;
            wait(wb_ack);
            @(posedge clk);
            wb_cyc = 0;
            wb_stb = 0;
            wb_we = 0;
        end
    endtask

    initial begin
        // Initialize
        $dumpfile("sim/waves.vcd");
        $dumpvars(0, tb_top);
        
        clk = 0;
        rst = 1;
        wb_cyc = 0;
        wb_stb = 0;
        wb_we = 0;
        wb_adr = 0;
        wb_dat_i = 0;

        // Reset
        #100;
        rst = 0;
        #100;

        // TEST 1: Configure Exposure Time (1000 cycles = 20us)
        $display("Configuring Exposure Time...");
        wb_write(4'h1, 32'd1000); 

        // TEST 2: Start Exposure
        $display("Starting Exposure...");
        wb_write(4'h0, 32'd1); 

        // Wait for Exposure to finish
        wait(status_led == 1);
        $display("Exposure Active...");
        wait(status_led == 0);
        $display("Exposure Done. Readout Starting...");

        // Wait for Readout Sequence (approximate time for simulation)
        #50000;
        
        $display("Simulation Complete.");
        $finish;
    end

endmodule