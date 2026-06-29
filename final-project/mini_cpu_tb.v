module mini_cpu_tb;
    reg clk, reset;
    reg [7:0] data_in;
    reg [1:0] opcode;
    wire [7:0] acc_out;
    wire zero_flag, carry_flag;

    mini_cpu_datapath dut(
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .opcode(opcode),
        .acc_out(acc_out),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag)
    );

    always #5 clk = ~clk;

    initial begin
    clk = 0;
    reset = 1;
    data_in = 8'b00000000;
    opcode = 2'b00;

    $dumpfile("waveform.vcd");
    $dumpvars(0, mini_cpu_tb);
    $monitor("time=%0t | data_in=%d opcode=%b | A=%d B=%d | acc_out=%d Z=%b C=%b", 
              $time, data_in, opcode, dut.regA_out, dut.regB_out, acc_out, zero_flag, carry_flag);

    #12 reset = 0;   // release reset right after first edge (now in IDLE)

    // --- Cycle 1: ADD test (10 + 5) ---
    @(posedge clk);              // this edge: IDLE -> LOAD_A. Set A's value NOW, it'll be captured at the NEXT edge.
    data_in = 8'b00001010;       // 10
    opcode  = 2'b00;

    @(posedge clk);              // this edge: LOAD_A -> LOAD_B (captures A=10 correctly). Now set B's value.
    data_in = 8'b00000101;       // 5

    @(posedge clk);              // this edge: LOAD_B -> EXECUTE (captures B=5 correctly)
    @(posedge clk);              // this edge: EXECUTE -> IDLE (acc captures ALU result)

    // --- Cycle 2: AND test (240 & 15) ---
    @(posedge clk);              // IDLE -> LOAD_A
    data_in = 8'b11110000;       // 240
    opcode  = 2'b10;

    @(posedge clk);              // LOAD_A -> LOAD_B
    data_in = 8'b00001111;       // 15

    @(posedge clk);              // LOAD_B -> EXECUTE
    @(posedge clk);              // EXECUTE -> IDLE (acc captures result)

    #20 $finish;
end

endmodule