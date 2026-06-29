module day6_test;
    reg clk, d;
    wire q;

    dff u1(clk, d, q);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, day6_test);

        clk = 0; d = 0;
        #12 d = 1;
        #10 d = 0;
        #10 d = 1;
        #20 $finish;
    end
endmodule