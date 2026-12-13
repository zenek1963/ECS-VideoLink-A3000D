`timescale 1ns/1ps
// Integration module. Only the six link_* port groups run to FPC pins.
// All other ports are internal signals of the carrier design.
module ecs_videolink #(parameter integer SYS_CLK_HZ=50_000_000) (
    input wire [11:0] link_d,
    input wire link_clk, link_hs, link_vs, link_bl,
    output wire link_en,
    input wire sys_clk, ready, phase_step, phase_increment,
    input wire h_positive, v_positive,
    input wire [11:0] h_first, h_end,
    input wire [10:0] v_first, v_end,
    output wire capture_clk, capture_reset_n, phase_done, locked,
    output wire [23:0] rgb,
    output wire hsync_active, vsync_active, de, line_start, field_start
);
    ecs_link_clock_7series #(.SYS_CLK_HZ(SYS_CLK_HZ)) clocks (
        .sys_clk, .ready, .link_clk, .phase_step, .phase_increment,
        .link_en, .capture_clk, .capture_reset_n, .phase_done, .locked
    );
    ecs_link_rx receiver (
        .sample_clk(capture_clk), .reset_n(capture_reset_n),
        .link_d, .link_hs, .link_vs, .link_bl,
        .h_positive, .v_positive, .h_first, .h_end, .v_first, .v_end,
        .rgb, .hsync_active, .vsync_active, .de, .line_start, .field_start
    );
endmodule
