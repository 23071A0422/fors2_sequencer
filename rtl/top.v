/*
 * Module: top
 * Description: Top-level integration of the FORS2 Sequencer.
 * - Wishbone Slave for control
 * - Exposure Timer for precision timing
 * - FSM for CCD sequencing
 * - LVDS Generator for physical clocks
 */

module top (
    input  wire        i_clk,
    input  wire        i_rst,

    // External Wishbone Interface
    input  wire        i_wb_cyc,
    input  wire        i_wb_stb,
    input  wire        i_wb_we,
    input  wire [3:0]  i_wb_adr,
    input  wire [31:0] i_wb_dat,
    output wire [31:0] o_wb_dat,
    output wire        o_wb_ack,

    // CCD Physical Interface (Mapped to IO pins later)
    output wire        o_ccd_p1,
    output wire        o_ccd_p2,
    output wire        o_ccd_s1,
    output wire        o_ccd_s2,
    output wire        o_ccd_rg,
    
    // Debug / Status LED
    output wire        o_status_led
);

    // Internal Signals
    wire        start_trigger;
    wire [31:0] exp_duration;
    wire        exp_active;
    wire        exp_done;
    
    wire [2:0]  fsm_state;
    wire        row_adv;
    wire        pix_adv;
    
    // 1. Wishbone Slave Interface
    wb_slave u_wb (
        .i_clk           (i_clk),
        .i_rst           (i_rst),
        .i_wb_cyc        (i_wb_cyc),
        .i_wb_stb        (i_wb_stb),
        .i_wb_we         (i_wb_we),
        .i_wb_adr        (i_wb_adr),
        .i_wb_dat        (i_wb_dat),
        .o_wb_dat        (o_wb_dat),
        .o_wb_ack        (o_wb_ack),
        .o_start_exposure(start_trigger),
        .o_exposure_time (exp_duration),
        .i_status        ({29'b0, fsm_state}) // Expose FSM state for debugging
    );

    // 2. Exposure Timer
    exposure_timer u_timer (
        .i_clk     (i_clk),
        .i_rst     (i_rst),
        .i_start   (start_trigger),
        .i_duration(exp_duration),
        .o_active  (exp_active),
        .o_done    (exp_done)
    );

    // 3. CCD Sequencer FSM
    ccd_fsm u_fsm (
        .i_clk          (i_clk),
        .i_rst          (i_rst),
        .i_exp_start    (start_trigger), // Could also wait for flush here
        .i_exp_done     (exp_done),
        .o_state        (fsm_state),
        .o_readout_en   (), // Unused at top level, internal FSM logic
        .o_row_advance  (row_adv),
        .o_pixel_advance(pix_adv)
    );

    // 4. LVDS Timing Generator
    lvds_timing u_lvds (
        .i_clk    (i_clk),
        .i_rst    (i_rst),
        .i_state  (fsm_state),
        .i_row_adv(row_adv),
        .i_pix_adv(pix_adv),
        .o_p1     (o_ccd_p1),
        .o_p2     (o_ccd_p2),
        .o_s1     (o_ccd_s1),
        .o_s2     (o_ccd_s2),
        .o_rg     (o_ccd_rg)
    );

    // Status LED logic (ON during exposure)
    assign o_status_led = exp_active;

endmodule