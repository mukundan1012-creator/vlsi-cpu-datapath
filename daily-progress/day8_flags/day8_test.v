module day8_test;
    reg [3:0] a, b;
    wire [3:0] sum;
    wire cout, zero_flag, carry_flag;

    adder4bit u1(a, b, sum, cout);
    flags u2(sum, cout, zero_flag, carry_flag);

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, day8_test);

        a = 4'b0000; b = 4'b0000; #10 $display("a=%b b=%b | sum=%b cout=%b Z=%b C=%b", a, b, sum, cout, zero_flag, carry_flag);
        a = 4'b0011; b = 4'b0001; #10 $display("a=%b b=%b | sum=%b cout=%b Z=%b C=%b", a, b, sum, cout, zero_flag, carry_flag);
        a = 4'b1111; b = 4'b0001; #10 $display("a=%b b=%b | sum=%b cout=%b Z=%b C=%b", a, b, sum, cout, zero_flag, carry_flag);
        a = 4'b1000; b = 4'b1000; #10 $display("a=%b b=%b | sum=%b cout=%b Z=%b C=%b", a, b, sum, cout, zero_flag, carry_flag);

        $finish;
    end
endmodule
