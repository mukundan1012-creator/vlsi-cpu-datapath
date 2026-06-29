module day5_test;
    reg a, b, cin;
    wire sum, cout;

    full_adder u1(a, b, cin, sum, cout);

    integer i;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, day5_test);

        for(i = 0; i < 8; i = i + 1)begin
            {a, b, cin} = i;
            #10 $display("a=%b b=%b cin=%b | sum=%b cout=%b", a, b, cin, sum, cout);
        end

        $finish;
    end
endmodule