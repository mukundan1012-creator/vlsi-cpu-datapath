module day9_test;
    reg clk, reset;
    wire [1:0] state;

    traffic_fsm u1(clk, reset, state);

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        $dumpfile("waveform.vcd");
        $dumpvars(0, day9_test);
        $monitor("time=%0t clk=%b reset=%b state=%b", $time, clk, reset, state);

        #12 reset = 0;
        #100 $finish;
    end
endmodule