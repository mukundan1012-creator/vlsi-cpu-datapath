module full_adder(input a, input b, input cin, output sum, output cout);
    wire sum1, carry1, carry2;

    half_adder ha1(a, b, sum1, carry1);        // Stage 1: A + B
    half_adder ha2(sum1, cin, sum, carry2);    // Stage 2: sum1 + Cin
    
    assign cout = carry1 | carry2;             // Carry out if either stage carried
endmodule