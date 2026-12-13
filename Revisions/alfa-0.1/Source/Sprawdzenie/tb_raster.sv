`timescale 1ns/1ps
// Nominal PAL / NTSC field lengths and a half-line displacement of VS.
// Tests source capture timing only; these windows are test profiles.
module tb_raster;
    logic clk=0, reset_n=0;
    always #1 clk=!clk;
    logic [11:0] data=0, lo_x=320, hi_x=1600;
    logic [10:0] lo_y=20, hi_y=250;
    logic hn=1, vn=1;
    wire [23:0] rgb;
    wire ah,av,de,ls,fs;
    ecs_link_rx receiver(clk,reset_n,data,hn,vn,!(hn && vn),1'b0,1'b0,
                         lo_x,hi_x,lo_y,hi_y,rgb,ah,av,de,ls,fs);
    integer fields=0, checked=0;
    task mode(input integer even_width, odd_width, lines);
        integer x,y,field,width,half,expected_y;
        logic previous_de,previous_fs,previous_ls;
        logic expected_h,expected_v,edge_v;
        begin
            reset_n=0;hn=1;vn=1;repeat(5) @(negedge clk);
            reset_n=1;repeat(4) @(negedge clk);
            previous_de=0;previous_fs=0;previous_ls=0;expected_y=0;
            for(field=0;field<2;field=field+1) begin
                fields=fields+1; half=field ? even_width/2 : 0;
                for(y=0;y<lines+field;y=y+1) begin
                    width=y[0] ? odd_width : even_width;
                    for(x=0;x<width;x=x+1) begin
                        @(negedge clk);
                        expected_h=(x<120);
                        expected_v=(y==0 && x>=half) || y==1 || y==2 || (y==3 && x<half);
                        edge_v=(y==0 && x==half);
                        hn=!expected_h;vn=!expected_v;data=data+1'b1;
                        if(edge_v) expected_y=0;
                        else if(x==0) expected_y=expected_y+1;
                        @(posedge clk); #0.1;
                        if(de!==previous_de || fs!==previous_fs || ls!==previous_ls)
                            $fatal(1,"raster field %d line %d sample %d",field,y,x);
                        previous_de=(x>=lo_x && x<hi_x && expected_y>=lo_y && expected_y<hi_y && !expected_h && !expected_v);
                        previous_fs=edge_v;previous_ls=(x==0);checked=checked+1;
                    end
                end
            end
        end
    endtask
    initial begin
        mode(1816,1816,312);
        mode(1816,1824,262);
        $display("PASS %0d complete test fields, %0d samples, alternating line lengths and half-line VS offset",fields,checked);
        $finish;
    end
endmodule
