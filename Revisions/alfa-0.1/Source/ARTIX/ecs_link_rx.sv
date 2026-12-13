`timescale 1ns/1ps
// Source-synchronous ECS receiver. Timing inputs come from internal mode registers.
// Update the crop and polarity while reset_n is low. Coordinates are in input
// samples and input lines, counted from the asserted H and V sync edges.
module ecs_link_rx (
    input  wire         sample_clk, reset_n,
    input  wire [11:0]  link_d,
    input  wire         link_hs, link_vs, link_bl,
    input  wire         h_positive, v_positive,
    input  wire [11:0]  h_first, h_end,
    input  wire [10:0]  v_first, v_end,
    output logic [23:0] rgb,
    output logic        hsync_active, vsync_active, de, line_start, field_start
);
    (* IOB = "TRUE" *) logic [11:0] data_q;
    (* IOB = "TRUE" *) logic hs_q, vs_q, bl_q;
    always_ff @(posedge sample_clk) begin
        data_q <= link_d;
        {hs_q, vs_q, bl_q} <= {link_hs, link_vs, link_bl};
    end

    wire h = h_positive ? hs_q : !hs_q;
    wire v = v_positive ? vs_q : !vs_q;
    logic prev_h, prev_v, sampled, saw_h, saw_v;
    logic [11:0] x;
    logic [10:0] y;
    wire h_edge = sampled && h && !prev_h;
    wire v_edge = sampled && v && !prev_v;
    wire [11:0] x_next = h_edge ? 12'd0 : (&x ? x : x + 1'b1);
    wire [10:0] y_next = v_edge ? 11'd0 : (h_edge && !(&y) ? y + 1'b1 : y);
    // FPC31 reports the two negative sync pulses. Programmable ECS polarities
    // are handled by h and v directly and do not use that auxiliary signal.
    wire sync_mask = h || v || (!h_positive && !v_positive && bl_q);
    always_ff @(posedge sample_clk or negedge reset_n) begin
        if (!reset_n) begin
            sampled <= 0; saw_h <= 0; saw_v <= 0;
            prev_h <= 0; prev_v <= 0; x <= '0; y <= '0;
            rgb <= '0; de <= 0; hsync_active <= 0; vsync_active <= 0;
            line_start <= 0; field_start <= 0;
        end else begin
            sampled <= 1;
            prev_h <= h; prev_v <= v;
            saw_h <= saw_h || h_edge; saw_v <= saw_v || v_edge;
            x <= x_next; y <= y_next;
            hsync_active <= h; vsync_active <= v;
            line_start <= h_edge; field_start <= v_edge;
            rgb <= { {2{data_q[11:8]}}, {2{data_q[7:4]}}, {2{data_q[3:0]}} };
            de <= saw_h && saw_v && !sync_mask
                  && x_next >= h_first && x_next < h_end
                  && y_next >= v_first && y_next < v_end;
        end
    end
endmodule
