module flags(input [3:0] result, input cout, output zero_flag, output carry_flag);
    assign zero_flag  = ~(result[3] | result[2] | result[1] | result[0]);
    assign carry_flag = cout;
endmodule