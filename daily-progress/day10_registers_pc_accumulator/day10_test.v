module day10_test;
    reg clk, reset, load;
    reg [3:0] data_in;
    wire [3:0] reg_out, pc_out, acc_out;

    register4bit u1(clk, reset, load, data_in, reg_out);
    pc u2(clk, reset, pc_out);
    accumulator u3(clk, reset, load, data_in, acc_out);

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        load = 0;
        data_in = 4'b0000;

        $dumpfile("waveform.vcd");
        $dumpvars(0, day10_test);
        $monitor("time=%0t reset=%b load=%b data_in=%b | reg_out=%b pc_out=%b acc_out=%b", 
                  $time, reset, load, data_in, reg_out, pc_out, acc_out);

        #12 reset = 0;

        // Test register/accumulator load behavior
        #10 data_in = 4'b1010; load = 1;   // load 1010 into register and accumulator
        #10 load = 0;                       // stop loading — both should now HOLD 1010
        #10 data_in = 4'b1111;              // change data_in, but load=0 — reg/acc should NOT change
        #20 load = 1; data_in = 4'b0101;    // load again with a new value

        #30 $finish;
    end
endmodule