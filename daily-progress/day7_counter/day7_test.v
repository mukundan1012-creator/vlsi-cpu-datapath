module day7_test;
    reg clk, reset;
    wire [3:0] count;

    counter4bit u1(clk, reset, count);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, day7_test);

        clk = 0;
        reset = 1;
        #12 reset = 0;

        #200 $finish;
    end
endmodule