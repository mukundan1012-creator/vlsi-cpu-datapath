module mini_cpu_datapath(
    input clk,
    input reset,
    input [7:0] data_in,
    input [1:0] opcode,
    output [7:0] acc_out,
    output zero_flag,
    output carry_flag
);

    // Internal wires connecting modules together
    wire load_a, load_b, load_acc;
    wire [7:0] regA_out, regB_out, alu_result;
    wire alu_cout;

    // Control FSM — generates timing signals
    control_fsm fsm(
        .clk(clk),
        .reset(reset),
        .load_a(load_a),
        .load_b(load_b),
        .load_acc(load_acc)
    );

    // Register A — captures data_in ONLY during LOAD_A state
    register8bit regA(
        .clk(clk),
        .reset(reset),
        .load(load_a),
        .data_in(data_in),
        .data_out(regA_out)
    );

    // Register B — captures data_in ONLY during LOAD_B state
    register8bit regB(
        .clk(clk),
        .reset(reset),
        .load(load_b),
        .data_in(data_in),
        .data_out(regB_out)
    );

    // ALU — computes on whatever Reg A and Reg B currently hold
    alu8bit alu(
        .a(regA_out),
        .b(regB_out),
        .opcode(opcode),
        .result(alu_result),
        .cout(alu_cout)
    );

    // Accumulator — captures ALU result ONLY during EXECUTE state
    register8bit acc(
        .clk(clk),
        .reset(reset),
        .load(load_acc),
        .data_in(alu_result),
        .data_out(acc_out)
    );

    // Flags — read the ALU's most recent output directly (combinational, always live)
    flags8bit flg(
        .result(alu_result),
        .cout(alu_cout),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag)
    );

endmodule