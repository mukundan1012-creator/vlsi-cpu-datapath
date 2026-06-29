module day2_test;
    reg a, b;
    wire sum, carry;

    half_adder u1(a, b, sum, carry);

    initial begin
        a = 0; b = 0;
        #10 $display("a=%b b=%b | SUM=%b CARRY=%b", a, b, sum, carry);

        a = 0; b = 1;
        #10 $display("a=%b b=%b | SUM=%b CARRY=%b", a, b, sum, carry);

        a = 1; b = 0;
        #10 $display("a=%b b=%b | SUM=%b CARRY=%b", a, b, sum, carry);

        a = 1; b = 1;
        #10 $display("a=%b b=%b | SUM=%b CARRY=%b", a, b, sum, carry);

        $finish;
    end
endmodule