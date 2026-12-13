`timescale 1ns/1ps
// Instantiate once at the common VideoLink input of the carrier. Use a regular
// clock-capable FPGA input for link_clk. Do not enable the cable from LOCKED:
// the adapter drives its forwarded clock only after link_en is high.
module ecs_link_clock_7series #(
    parameter integer SYS_CLK_HZ = 50_000_000
) (
    input  wire sys_clk, ready, link_clk,
    input  wire phase_step, phase_increment,
    output wire link_en, capture_clk, capture_reset_n, phase_done, locked
);
    assign link_en = ready;
    // Clock supervision runs from the carrier, independent of the captured video.
    // Wait 15 ms of continuous reference activity after enable or loss of input.
    localparam integer SETTLE_CYCLES = 15 * (SYS_CLK_HZ / 1000);
    localparam integer GAP_CYCLES = SYS_CLK_HZ / 50000; // 20 us
    wire monitor_clk;
    BUFG monitor_global (.I(link_clk), .O(monitor_clk));
    logic [3:0] divide_monitor;
    always_ff @(posedge monitor_clk or negedge ready)
        if (!ready) divide_monitor <= '0;
        else divide_monitor <= divide_monitor + 1'b1;
    (* ASYNC_REG = "TRUE" *) logic [1:0] seen_toggle;
    logic last_toggle, have_edge;
    logic [$clog2(GAP_CYCLES+1)-1:0] quiet;
    logic [$clog2(SETTLE_CYCLES+1)-1:0] steady;
    wire ref_alive = have_edge && quiet < GAP_CYCLES;
    always_ff @(posedge sys_clk or negedge ready) begin
        if (!ready) begin
            seen_toggle <= '0; last_toggle <= 0; have_edge <= 0;
            quiet <= '0; steady <= '0;
        end else begin
            seen_toggle <= {seen_toggle[0],divide_monitor[3]};
            last_toggle <= seen_toggle[1];
            if (seen_toggle[1] != last_toggle) begin
                quiet <= '0; have_edge <= 1;
            end else if (quiet < GAP_CYCLES) quiet <= quiet + 1'b1;
            if (!ref_alive) steady <= '0;
            else if (steady < SETTLE_CYCLES) steady <= steady + 1'b1;
        end
    end
    wire mmcm_reset = !ready || !ref_alive || steady < SETTLE_CYCLES;
    wire fb, fb_buf, clk_out, mmcm_locked;
    assign locked = mmcm_locked;
    BUFG feedback (.I(fb), .O(fb_buf));
    BUFG capture_global (.I(clk_out), .O(capture_clk));
    MMCME2_ADV #(
        .BANDWIDTH("OPTIMIZED"), .CLKIN1_PERIOD(34.920),
        .DIVCLK_DIVIDE(1), .CLKFBOUT_MULT_F(32.0),
        .CLKOUT0_DIVIDE_F(32.0), .CLKOUT0_PHASE(0.0),
        .CLKOUT0_USE_FINE_PS("TRUE"), .CLKFBOUT_USE_FINE_PS("FALSE"),
        .STARTUP_WAIT("FALSE")
    ) sample_mmcm (
        .CLKIN1(link_clk), .CLKIN2(1'b0), .CLKINSEL(1'b1),
        .CLKFBIN(fb_buf), .CLKFBOUT(fb), .CLKOUT0(clk_out),
        .RST(mmcm_reset), .PWRDWN(1'b0), .LOCKED(mmcm_locked),
        .PSCLK(sys_clk), .PSEN(phase_step), .PSINCDEC(phase_increment),
        .PSDONE(phase_done),
        .DCLK(sys_clk), .DEN(1'b0), .DWE(1'b0), .DADDR(7'd0), .DI(16'd0)
    );
    wire async_reset = mmcm_reset || !mmcm_locked;
    (* ASYNC_REG = "TRUE" *) logic [2:0] release_pipe;
    always_ff @(posedge capture_clk or posedge async_reset) begin
        if (async_reset) release_pipe <= 3'b000;
        else release_pipe <= {release_pipe[1:0],1'b1};
    end
    assign capture_reset_n = release_pipe[2];
endmodule
