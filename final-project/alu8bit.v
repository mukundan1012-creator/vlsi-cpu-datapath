module alu8bit(
    input [7:0] a,
    input [7:0] b,
    input [1:0] opcode,
    output [7:0] result,
    output cout
);

    wire [7:0] add_result, sub_result, and_result, or_result;
    wire add_cout, sub_cout;

    // ADD: a + b, cin = 0
    assign {add_cout, add_result} = a + b;

    // SUB: a + (~b) + 1  -->  two's complement subtraction using the same adder logic
    assign {sub_cout, sub_result} = a + (~b) + 1;

    // AND / OR: simple bitwise ops, no carry concept
    assign and_result = a & b;
    assign or_result  = a | b;

    // 4-to-1 MUX: select result based on opcode
    assign result = (opcode == 2'b00) ? add_result :
                     (opcode == 2'b01) ? sub_result :
                     (opcode == 2'b10) ? and_result :
                     or_result;   // opcode == 2'b11

    // Carry-out only meaningful for ADD/SUB; gated so AND/OR don't report stale carry
    assign cout = (opcode == 2'b00) ? add_cout :
                  (opcode == 2'b01) ? sub_cout :
                  1'b0;

endmodule