/*
 * Module: ccd_fsm
 * Description: Main Finite State Machine for FORS2-style sequencing.
 * Cycles through Reset -> Exposure -> Readout (Pixel/Line loops).
 */

module ccd_fsm (
    input  wire        i_clk,
    input  wire        i_rst,
    
    // Control Signals
    input  wire        i_exp_start,
    input  wire        i_exp_done,
    
    // Status Outputs
    output reg  [2:0]  o_state,
    output reg         o_readout_en,
    output reg         o_row_advance,
    output reg         o_pixel_advance
);

    // State Encoding
    localparam S_IDLE      = 3'd0;
    localparam S_FLUSH     = 3'd1; // Clear CCD before exposure
    localparam S_EXPOSE    = 3'd2; // Integrating light
    localparam S_READ_PIX  = 3'd3; // Reading analog pixel
    localparam S_SHIFT_H   = 3'd4; // Serial register shift
    localparam S_SHIFT_V   = 3'd5; // Parallel transfer (Line shift)
    localparam S_DONE      = 3'd6;

    reg [2:0] state, next_state;
    
    // Counters for a tiny dummy image (e.g. 16x16) for simulation
    reg [15:0] pix_cnt;
    reg [15:0] line_cnt;
    
    localparam PIXELS_PER_LINE = 16;
    localparam LINES_PER_FRAME = 16;

    // State Transition Logic
    always @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            state <= S_IDLE;
            pix_cnt <= 0;
            line_cnt <= 0;
        end else begin
            state <= next_state;
            
            // Pixel/Line Counters
            if (state == S_SHIFT_H) 
                pix_cnt <= pix_cnt + 1;
            else if (state == S_SHIFT_V) begin
                pix_cnt <= 0;
                line_cnt <= line_cnt + 1;
            end else if (state == S_IDLE) begin
                pix_cnt <= 0;
                line_cnt <= 0;
            end
        end
    end

    // Next State Logic
    always @(*) begin
        next_state = state;
        o_readout_en = 1'b0;
        o_row_advance = 1'b0;
        o_pixel_advance = 1'b0;

        case (state)
            S_IDLE: begin
                if (i_exp_start) next_state = S_FLUSH;
            end
            
            S_FLUSH: begin
                // Simple dummy flush state
                next_state = S_EXPOSE;
            end

            S_EXPOSE: begin
                if (i_exp_done) next_state = S_READ_PIX;
            end

            S_READ_PIX: begin
                o_readout_en = 1'b1;
                // Simulate ADC conversion time (1 cycle for simplicity here)
                next_state = S_SHIFT_H;
            end

            S_SHIFT_H: begin
                o_pixel_advance = 1'b1;
                if (pix_cnt < PIXELS_PER_LINE - 1)
                    next_state = S_READ_PIX;
                else
                    next_state = S_SHIFT_V;
            end

            S_SHIFT_V: begin
                o_row_advance = 1'b1;
                if (line_cnt < LINES_PER_FRAME - 1)
                    next_state = S_READ_PIX; // New line, restart pixel read
                else
                    next_state = S_DONE;     // Frame done
            end

            S_DONE: begin
                next_state = S_IDLE;
            end
            
            default: next_state = S_IDLE;
        endcase
    end
    
    // Output assignment for debugging
    always @(posedge i_clk) o_state <= state;

endmodule