module register4bit(input clk, input reset, input load, input [3:0] data_in, output reg [3:0] data_out);
    always @(posedge clk) begin
        if (reset)
            data_out <= 4'b0000;
        else if (load)
            data_out <= data_in;
        // no else: holds previous value if load=0 and reset=0
    end
endmodule