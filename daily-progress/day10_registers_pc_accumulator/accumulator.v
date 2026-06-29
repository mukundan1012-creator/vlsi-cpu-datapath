module accumulator(input clk, input reset, input load, input [3:0] alu_result, output reg [3:0] acc_out);
    always @(posedge clk) begin
        if (reset)
            acc_out <= 4'b0000;
        else if (load)
            acc_out <= alu_result;
    end
endmodule