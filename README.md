# VLSI CPU Datapath — 11-Day Verilog Sprint

An 11-day, day-by-day progression through digital logic design in Verilog — starting from basic logic gates and ending in a working **Mini CPU Datapath** (8-bit ALU + registers + control FSM + flags).

## What this demonstrates

- RTL design fundamentals in Verilog (combinational + sequential logic)
- Simulation and waveform-based verification (Icarus Verilog + GTKWave)
- Hierarchical hardware design (building complex modules from simpler, tested ones)
- Real debugging experience, including a race-condition bug found and fixed during testbench development

## Repo structure

```
daily-progress/
  day0_setup/            - toolchain setup (Icarus Verilog, GTKWave)
  day1_logic_gates/      - AND, OR, NOT gates
  day2_half_adder/       - XOR + AND based half adder
  day3_full_adder/       - hierarchical full adder (built from half adders)
  day4_mux/              - 2-to-1 multiplexer
  day5_testbench_waveform/ - testbench looping + VCD waveform generation
  day6_dflipflop/        - first sequential element, edge-triggered storage
  day7_counter/          - 4-bit self-incrementing counter with reset
  day8_flags/            - 4-bit ripple-carry adder + zero/carry flags
  day9_fsm/               - traffic-light FSM (state register + next-state logic)
  day10_registers/       - generic register, Program Counter, Accumulator

final-project/
  alu8bit.v              - 8-bit ALU (ADD/SUB/AND/OR via shared adder + MUX)
  flags8bit.v            - zero/carry flag generation
  register8bit.v         - reusable load-enable register (used for Reg A, Reg B, Accumulator)
  control_fsm.v           - 4-state control FSM (IDLE -> LOAD_A -> LOAD_B -> EXECUTE)
  mini_cpu_datapath.v     - top-level integration of all modules
  mini_cpu_tb.v           - testbench (includes fix for a clock-edge race condition)
```

## Architecture overview

```
External inputs: clk, reset, data_in[7:0], opcode[1:0]
                              |
                              v
                    +-------------------+
                    |   Control FSM     |
                    | IDLE->LOAD_A->    |
                    | LOAD_B->EXECUTE   |
                    +---+-----+-----+---+
                       load_a load_b load_acc
                        v       v       |
                   +------+ +------+    |
        data_in -->| Reg A| | Reg B|<-- data_in
                   +--+---+ +--+---+
                      |         |
                      v         v
                  +-----------------+
        opcode -->|       ALU       |
                  | ADD/SUB/AND/OR  |
                  +---+---------+---+
                  result      cout
                     |           |
                     v           v
                 +-------+   +-------+
       load_acc->| Acc   |   | Flags |<--(result, cout)
                 +---+---+   +---+---+
                     v           v
                acc_out     zero_flag, carry_flag
               (top-level outputs)
```

## Opcode table

| opcode | Operation |
|--------|-----------|
| 00     | ADD (a + b) |
| 01     | SUB (a + ~b + 1, two's complement) |
| 10     | AND (a & b) |
| 11     | OR  (a \| b) |

## How to run the capstone

```bash
cd final-project
iverilog -o mini_cpu_tb.vvp alu8bit.v flags8bit.v register8bit.v control_fsm.v mini_cpu_datapath.v mini_cpu_tb.v
vvp mini_cpu_tb.vvp
gtkwave waveform.vcd
```

## Verified test results

| Cycle | A   | B  | Opcode | Result (acc_out) |
|-------|-----|----|--------|-------------------|
| 1     | 10  | 5  | ADD    | 15                |
| 2     | 240 | 15 | AND    | 0                 |

### Waveform (GTKWave)

![Mini CPU Datapath waveform](final-project/waveform_screenshot.png)

`acc_out` shows `00 -> 0F (15, ADD result) -> 00 (AND result)`, matching the table above exactly.

## Notable bug fixed during development

The testbench originally changed `reset` and other DUT inputs using `@(posedge clk)` with no delay — racing against the FSM's own `always @(posedge clk)` block reacting to the same edge. Fixed by ensuring signal changes near a clock edge don't land exactly on it (either via a small `#1` delay after the edge, or by using a flat `#N` delay for reset release instead of edge-aligning it).

## Non-goals (by design)

This is a simplified datapath demonstration, not a full CPU — there is no instruction memory, no instruction fetch/decode, and no assembler. The control FSM manually sequences a fixed operation cycle to demonstrate how an ALU, registers, and control logic interact.