module day1_test;
    reg a, b;          // reg = something we can manually control/drive in simulation
    wire and_out, or_out, not_out;

    and_gate u1(a, b, and_out);   // u1 = an "instance" of and_gate — wiring it into this test
    or_gate  u2(a, b, or_out);
    not_gate u3(a, not_out);

    initial begin
        a = 0; b = 0;
        #10 $display("a=%b b=%b | AND=%b OR=%b NOT(a)=%b", a, b, and_out, or_out, not_out);

        a = 0; b = 1;
        #10 $display("a=%b b=%b | AND=%b OR=%b NOT(a)=%b", a, b, and_out, or_out, not_out);

        a = 1; b = 0;
        #10 $display("a=%b b=%b | AND=%b OR=%b NOT(a)=%b", a, b, and_out, or_out, not_out);

        a = 1; b = 1;
        #10 $display("a=%b b=%b | AND=%b OR=%b NOT(a)=%b", a, b, and_out, or_out, not_out);

        $finish;
    end
endmodule