/*
 * Module: exposure_timer
 * Description: Precision down-counter for exposure duration control.
 * Accuracy: Deterministic to +/- 1 clock cycle (e.g., +/- 20ns at 50MHz).
 */

module exposure_timer (
    input  wire        i_clk,
    input  wire        i_rst,
    input  wire        i_start,
    input  wire [31:0] i_duration, // In clock cycles
    output reg         o_active,   // High during exposure
    output reg         o_done      // Pulses high when finished
);

    reg [31:0] counter;

    always @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_active <= 1'b0;
            o_done   <= 1'b0;
            counter  <= 32'b0;
        end else begin
            // Default pulse
            o_done <= 1'b0;

            if (i_start && !o_active) begin
                o_active <= 1'b1;
                counter  <= i_duration;
            end else if (o_active) begin
                if (counter == 32'b0) begin
                    o_active <= 1'b0;
                    o_done   <= 1'b1;
                end else begin
                    counter <= counter - 1;
                end
            end
        end
    end

endmodule
