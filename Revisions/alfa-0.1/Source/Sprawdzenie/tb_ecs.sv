`timescale 1ns/1ps
module tb_ecs;
    logic [11:0] px=0;
    logic hs=1, vs=1, cdac=0, en=0, rst=0;
    real half_ref=70.484;
    always #(half_ref) cdac=!cdac;
    wire [11:0] data;
    wire clk, ch, cv, cb;
    ecs_board_model board(px,hs,vs,cdac,en,data,clk,ch,cv,cb);
    wire sample_clk;
    assign #6 sample_clk=clk;
    wire [23:0] rgb;
    wire h,v,de,ls,fs;
    logic hp=0,vp=0;
    ecs_link_rx rx(sample_clk,rst,data,ch,cv,cb,hp,vp,
                   12'd7,12'd29,11'd2,11'd8,rgb,h,v,de,ls,fs);
    integer i,x,y,cases=0,checks=0;
    reg [23:0] last_rgb;
    reg last_h,last_v,last_de,last_ls,last_fs;
    reg [11:0] val;
    task screen(input integer htotal,input integer vtotal,input integer nonstandard);
        begin
            hp=nonstandard; vp=nonstandard;
            rst=0; hs=!hp; vs=!vp; repeat(12) @(negedge clk);
            rst=1; last_rgb=0;
            // Each field starts with coincident sync edges. The first field is for acquisition.
            for(i=0;i<2;i=i+1) for(y=0;y<vtotal;y=y+1) for(x=0;x<htotal;x=x+1) begin
                @(negedge clk);
                hs=(x<3) ? hp : !hp;
                vs=(y==0) ? vp : !vp;
                val=(x+htotal*y+17*i+342)&4095; px=val;
                @(posedge sample_clk); #1;
                if(i==1 && (rgb!==last_rgb || h!==last_h || v!==last_v || de!==last_de ||
                             ls!==last_ls || fs!==last_fs))
                    $fatal(1,"window/sync mismatch at %d,%d polarity %d",x,y,hp);
                last_rgb={{2{val[11:8]}},{2{val[7:4]}},{2{val[3:0]}}};
                last_h=(x<3);last_v=(y==0);last_de=(x>=7 && x<29 && y>=2 && y<8);
                last_ls=(x==0);last_fs=(x==0 && y==0);
                if (i==1) checks=checks+1;
            end
        end
    endtask
    task palette;
        real t1,t2,period,err;
        begin
            hs=1;vs=1;hp=0;vp=0;rst=1;repeat(20) @(negedge clk);
            @(posedge clk);t1=$realtime;repeat(4) @(posedge clk);t2=$realtime;
            period=(t2-t1)/4;err=period-half_ref/2;
            if(err>0.004 || err < -0.004) $fatal(1,"wrong PLL multiply");
            for(integer k=0;k<4096;k=k+1) begin
                @(negedge clk);px=k;hs=k[0];vs=k[1];#1;
                if(data!==px || ch!==hs || cv!==vs || cb!==!(hs&&vs)) $fatal(1,"slot/FPC map");
                @(posedge sample_clk);#1;
                if(k>0 && rgb!==last_rgb) $fatal(1,"RGB decode, input %h",k);
                last_rgb={{2{px[11:8]}},{2{px[7:4]}},{2{px[3:0]}}};cases=cases+1;
            end
            @(posedge sample_clk);#1;if(rgb!==24'hffffff)$fatal(1,"white endpoint");
            $display("PASS 4096 RGB444 colours, recovered-clock period %0.3f ns",period);
        end
    endtask
    initial begin
        #1;if({data,clk,ch,cv,cb}!==16'hzzzz)$fatal(1,"disabled bus");
        en=1; palette(); screen(40,11,0);
        half_ref=69.841;repeat(15) @(posedge cdac);
        palette(); screen(44,13,0); screen(40,11,1);
        rst=0;en=0;#1;if({data,clk,ch,cv,cb}!==16'hzzzz)$fatal(1,"outputs held on disable");
        $display("PASS %0d colours, %0d crop/sync samples, normal and inverted polarities, 16 outputs Hi-Z",cases,checks);
        $finish;
    end
    initial begin #2000000; $fatal(1,"timeout"); end
endmodule
