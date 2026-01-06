/*
 * Module: wb_slave
 * Description: Simple Wishbone B4 Pipeline Slave for Register Access
 * Function: Maps 32-bit registers to Wishbone bus address space.
 * - Addr 0x00: Control Register (Bit 0 = Start Exposure)
 * - Addr 0x04: Exposure Duration (in clock cycles)
 * - Addr 0x08: Status Register (Read Only)
 */

module wb_slave (
    input  wire        i_clk,
    input  wire        i_rst,
    
    // Wishbone Interface
    input  wire        i_wb_cyc,  // Cycle Valid
    input  wire        i_wb_stb,  // Strobe
    input  wire        i_wb_we,   // Write Enable
    input  wire [3:0]  i_wb_adr,  // Address (Word aligned)
    input  wire [31:0] i_wb_dat,  // Data In
    output reg  [31:0] o_wb_dat,  // Data Out
    output reg         o_wb_ack,  // Acknowledge

    // Hardware Interface
    output reg         o_start_exposure,
    output reg  [31:0] o_exposure_time,
    input  wire [31:0] i_status
);

    // Register Map Addresses (Word Aligned inputs assumed)
    localparam ADDR_CTRL   = 4'h0;
    localparam ADDR_TIME   = 4'h1; // Corresponds to byte offset 0x4
    localparam ADDR_STATUS = 4'h2; // Corresponds to byte offset 0x8

    always @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_wb_ack <= 1'b0;
            o_wb_dat <= 32'b0;
            o_start_exposure <= 1'b0;
            o_exposure_time <= 32'd5000; // Default safety value
        end else begin
            // Pulse reset
            o_wb_ack <= 1'b0;
            o_start_exposure <= 1'b0; // Self-clearing trigger

            // Wishbone Handling
            if (i_wb_cyc && i_wb_stb && !o_wb_ack) begin
                o_wb_ack <= 1'b1; // Single cycle ACK

                // Write Operation
                if (i_wb_we) begin
                    case (i_wb_adr)
                        ADDR_CTRL: begin
                            o_start_exposure <= i_wb_dat[0];
                        end
                        ADDR_TIME: begin
                            o_exposure_time <= i_wb_dat;
                        end
                    endcase
                end 
                // Read Operation
                else begin
                    case (i_wb_adr)
                        ADDR_CTRL:   o_wb_dat <= {31'b0, o_start_exposure};
                        ADDR_TIME:   o_wb_dat <= o_exposure_time;
                        ADDR_STATUS: o_wb_dat <= i_status;
                        default:     o_wb_dat <= 32'hDEADBEEF;
                    endcase
                end
            end
        end
    end

endmodule