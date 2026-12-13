`timescale 1ns/1ps
// Simulation-only substitutes for the clock supervisor test. CLKOUT0 follows
// CLKIN1; this model does not verify physical lock, dynamic phase or jitter.
module BUFG(input wire I, output wire O); assign O=I; endmodule
module MMCME2_ADV #(
    parameter BANDWIDTH="OPTIMIZED", parameter real CLKIN1_PERIOD=35.0,
    parameter integer DIVCLK_DIVIDE=1, parameter real CLKFBOUT_MULT_F=32.0,
    parameter real CLKOUT0_DIVIDE_F=32.0, CLKOUT0_PHASE=0.0,
    parameter CLKOUT0_USE_FINE_PS="TRUE", CLKFBOUT_USE_FINE_PS="FALSE",
    parameter STARTUP_WAIT="FALSE"
) (
    input wire CLKIN1,CLKIN2,CLKINSEL,CLKFBIN,RST,PWRDWN,
               PSCLK,PSEN,PSINCDEC,DCLK,DEN,DWE,
    input wire [6:0] DADDR, input wire [15:0] DI,
    output wire CLKFBOUT,CLKOUT0, output logic LOCKED,PSDONE
);
    assign CLKFBOUT=CLKIN1;
    assign CLKOUT0=RST?1'b0:CLKIN1;
    always @(posedge CLKIN1 or posedge RST)
        if(RST) LOCKED<=0; else LOCKED<=1;
    always @(posedge PSCLK) PSDONE<=PSEN;
endmodule
