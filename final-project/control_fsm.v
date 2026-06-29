module control_fsm(
    input clk,
    input reset,
    output load_a,
    output load_b,
    output load_acc
);

    parameter IDLE = 2'b00, LOAD_A = 2'b01, LOAD_B = 2'b10, EXECUTE = 2'b11;

    reg [1:0] state, next_state;

    // Block 1: State Register
    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Block 2: Next-State Logic
    always @(*) begin
        case (state)
            IDLE:    next_state = LOAD_A;
            LOAD_A:  next_state = LOAD_B;
            LOAD_B:  next_state = EXECUTE;
            EXECUTE: next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

    // Block 3: Output logic (Moore machine — depends only on current state)
    assign load_a   = (state == LOAD_A);
    assign load_b   = (state == LOAD_B);
    assign load_acc = (state == EXECUTE);

endmodule