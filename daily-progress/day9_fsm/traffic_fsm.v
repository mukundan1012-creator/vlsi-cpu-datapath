module traffic_fsm(input clk, input reset, output reg [1:0] state);

    parameter RED = 2'b00, GREEN = 2'b01, YELLOW = 2'b10;

    reg [1:0] next_state;

    always @(posedge clk) begin
        if (reset)
            state <= RED;
        else
            state <= next_state;
    end

    always @(*) begin
        case (state)
            RED:     next_state = GREEN;
            GREEN:   next_state = YELLOW;
            YELLOW:  next_state = RED;
            default: next_state = RED;
        endcase
    end

endmodule