/*
 * Module: lvds_timing
 * Description: Generates physical CCD clock phases based on FSM state.
 * Emulates the timing pattern for a generic 2-phase CCD.
 */

module lvds_timing (
    input  wire       i_clk,
    input  wire       i_rst,
    
    // FSM Inputs
    input  wire [2:0] i_state,
    input  wire       i_row_adv,
    input  wire       i_pix_adv,
    
    // CCD Physical Outputs (Logic Level -> LVDS driver in FPGA IO)
    output reg        o_p1,  // Parallel Phase 1
    output reg        o_p2,  // Parallel Phase 2
    output reg        o_s1,  // Serial Phase 1
    output reg        o_s2,  // Serial Phase 2
    output reg        o_rg   // Reset Gate
);

    localparam S_IDLE      = 3'd0;
    localparam S_FLUSH     = 3'd1;
    localparam S_EXPOSE    = 3'd2;
    localparam S_READ_PIX  = 3'd3;
    localparam S_SHIFT_H   = 3'd4;
    localparam S_SHIFT_V   = 3'd5;

    always @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            {o_p1, o_p2} <= 2'b10; // Default Hold State
            {o_s1, o_s2} <= 2'b10;
            o_rg         <= 1'b0;
        end else begin
            case (i_state)
                S_IDLE, S_EXPOSE: begin
                    // Static Hold
                    {o_p1, o_p2} <= 2'b10; 
                    {o_s1, o_s2} <= 2'b10;
                    o_rg         <= 1'b0;
                end

                S_SHIFT_V: begin
                    // Simple Parallel Clock Toggle (Line Transfer)
                    // In real hardware, this needs careful overlap timing
                    o_p1 <= ~o_p1;
                    o_p2 <= ~o_p2;
                end

                S_SHIFT_H, S_READ_PIX: begin
                    // Serial Register Clocking
                    o_s1 <= ~o_s1;
                    o_s2 <= ~o_s2;
                    
                    // Pulse Reset Gate once per pixel
                    if (i_state == S_READ_PIX) 
                        o_rg <= 1'b1; 
                    else 
                        o_rg <= 1'b0;
                end
                
                default: begin
                    {o_p1, o_p2} <= 2'b10;
                    {o_s1, o_s2} <= 2'b10;
                    o_rg         <= 1'b0;
                end
            endcase
        end
    end

endmodule