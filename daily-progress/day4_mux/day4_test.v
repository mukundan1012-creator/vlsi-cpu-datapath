module day4_test;
    reg in0, in1, sel;
    wire out;

    mux2to1 u1(in0, in1, sel, out);

    initial begin
        in0=0; in1=0; sel=0; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=0; in1=1; sel=0; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=1; in1=0; sel=0; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=1; in1=1; sel=0; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=0; in1=0; sel=1; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=0; in1=1; sel=1; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=1; in1=0; sel=1; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        in0=1; in1=1; sel=1; #10 $display("sel=%b in0=%b in1=%b | OUT=%b", sel, in0, in1, out);
        $finish;
    end
endmodule