`timescale 1ns/1ps
module tb_clock;
    logic sys_clk=0, oscillator=0, cable=1, ready=1;
    wire clk,en,reset_n,locked,done;
    always #50 sys_clk=!sys_clk;
    always #17.62 oscillator=!oscillator;
    wire line=(en && cable) ? oscillator : 1'b0;
    ecs_link_clock_7series #(.SYS_CLK_HZ(10_000_000)) clocks(
        .sys_clk, .link_clk(line), .ready, .phase_step(1'b0), .phase_increment(1'b0),
        .link_en(en), .capture_clk(clk), .capture_reset_n(reset_n),
        .locked, .phase_done(done)
    );
    initial begin
        #1;ready=0;#1000;
        if(en!==0 || reset_n!==0) $fatal(1,"idle");
        ready=1;#1;if(en!==1 || reset_n!==0) $fatal(1,"startup order");
        #14_900_000;if(reset_n!==0) $fatal(1,"settling time too short");
        #200_000;if(reset_n!==1 || locked!==1) $fatal(1,"no acquisition");
        cable=0;#25_000;
        if(en!==1 || reset_n!==0 || locked!==0) $fatal(1,"no stopped-clock reset");
        cable=1;#15_100_000;if(reset_n!==1) $fatal(1,"no reacquisition");
        ready=0;#1;if(en!==0 || reset_n!==0) $fatal(1,"disable");
        $display("PASS enable before clock, settling delay, clock loss at fixed LINK_EN, reacquisition and disable");
        $finish;
    end
endmodule
