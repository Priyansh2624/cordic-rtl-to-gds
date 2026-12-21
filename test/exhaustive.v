`timescale 1ns/1ps
module exhaustive;
    reg clk=0, rst_n=0;
    reg [7:0] data=0, ctrl=0;
    wire [7:0] out, status, oe;
    integer a,b;
    reg [7:0] mag;
    tt_um_Priyansh2624_cordic dut(data,out,ctrl,status,oe,1'b1,clk,rst_n);
    always #5 clk = ~clk;
    initial begin
        @(negedge clk);
        rst_n=1;
        for (a=-128;a<128;a=a+1)
            for (b=-128;b<128;b=b+1) begin
                ctrl=3; data=a[7:0];
                @(negedge clk);
                ctrl=0; data=b[7:0];
                repeat(14) @(negedge clk);
                if (status[6:4] !== 3'b110 || oe !== 8'hf0) $fatal;
                mag=out; ctrl=8; #1;
                $display("%0d %0d %0d %0d",a,b,mag,{status[7],out});
            end
        $finish;
    end
endmodule
