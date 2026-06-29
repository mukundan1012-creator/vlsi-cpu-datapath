module flags8bit(input [7:0] result, input cout, output zero_flag, output carry_flag);
    assign zero_flag  = ~(|result);
    assign carry_flag = cout;
endmodule