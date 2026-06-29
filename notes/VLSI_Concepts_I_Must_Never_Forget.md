# VLSI Concepts I Must Never Forget
### Quick-reference notes — 11-Day Verilog Sprint (Logic Gates -> Mini CPU Datapath)

---

## Day 1 — Logic Gates & Verilog Fundamentals

- **Hardware is described, not programmed.** A `module` describes a permanent piece of hardware, not a function that "runs."
- `assign out = a & b;` creates a **continuous wire connection** — `out` is ALWAYS equal to `a&b`, in real time, forever. Not a one-time calculation.
- `&` = AND, `|` = OR, `~` = NOT.
- **reg vs wire — the actual rule:** if a signal is assigned inside an `initial`/`always` block (using `=` or `<=`), it must be `reg`. If it's driven by `assign` or by a module's output port, it must be `wire`. You cannot manually force a value onto a `wire`.
- **Instantiation != function call.** `and_gate u1(a, b, out);` physically *places* a permanent copy of that circuit, wired in — like soldering a chip onto a board. It doesn't "run once and return."

---

## Day 2 — Half Adder

- **SUM = A^B (XOR)**, **CARRY = A&B (AND)**. Derive from truth table, don't memorize.
- XOR specifically means "are these two different?" — exactly matches single-bit addition without carry.
- "Half" adder = no carry-IN support. Can't chain for multi-bit addition.

---

## Day 3 — Full Adder

- 3 inputs (A, B, Cin), 2 outputs (Sum, Cout).
- **Full Adder = 2 Half Adders + 1 OR gate.** Stage 1 adds A+B; Stage 2 adds (Stage 1's sum) + Cin; Cout = OR of both stages' carries.
- This is **hierarchical design** — reusing a smaller, tested module inside a bigger one. This is how real chip design scales.
- carry1 and carry2 can never both be 1 simultaneously in this circuit (carry1=1 forces sum1=0, which forces carry2=0) — a built-in proof of correctness.

---

## Day 4 — Multiplexer (MUX)

- MUX = hardware "switch" — picks ONE input based on a select line.
- 2-to-1: `OUT = (~sel & in0) | (sel & in1)`. The unselected branch is **forced to 0**, not just ignored — it's electrically shut off.
- 4-to-1 MUX = 4 AND gates (one per input, each gated by a unique combination of 2 select bits) feeding into ONE wide OR gate — flat structure, not nested ORs.
- This "force unselected branch to 0" pattern reappears constantly in ALU design (Day 11).

---

## Day 5 — Testbenches & Waveforms

- `$dumpfile("waveform.vcd")` + `$dumpvars(0, module_name)` records a waveform; the `0` means recurse into ALL sub-modules too.
- `.vcd` = Value Change Dump — a timestamped log of every signal transition. GTKWave draws this as a timing diagram (same format real engineers use on logic analyzers).
- **Loop pattern for testbenches:** `for (i=0; i<8; i=i+1) begin {a,b,cin} = i; ... end` — `{a,b,cin} = i` packs i's bits directly into multiple signals (concatenation operator).
- In GTKWave, internal/nested signals (e.g. `u1.sum1`) only appear after **expanding** the tree (click the + / arrow) — they don't show by default.
- **Combinational logic invariant:** if inputs don't change, outputs CANNOT change on their own. No memory = no spontaneous change. This is the defining test for "is this combinational or sequential?"

---

## Day 6 — D Flip-Flop (first sequential element)

- DFF only updates Q at the exact rising edge of CLK (`posedge`). Ignores D at all other times.
- **Edge-triggered, not level-triggered** — captures one precise instant, not "whenever CLK happens to be 1."
- `always @(posedge clk) q <= d;` — note `output reg q` is required since q is now assigned inside an always block.
- **CRITICAL BUG CLASS:** always explicitly initialize `clk` (and any reg you drive) — e.g. `clk = 0;` — before relying on it. Uninitialized regs start as `x` (unknown), and `x` is "sticky": `~x = x`, and `posedge` may never reliably fire out of `x`. This caused a real bug on Day 9 that wasted significant debug time.
- Setup time concept (informal): a data input must settle to its new value with enough margin BEFORE the clock edge, or it won't be captured correctly that cycle.

---

## Day 7 — Counter

- `reg [3:0] count;` — multi-bit register, ONE signal that is 4 bits wide (not 4 separate wires).
- `count <= count + 1;` inside `always @(posedge clk)` — this is a **feedback loop** (output feeds back into its own input), made safe specifically because it's captured by a flip-flop, not raw combinational feedback.
- **Synchronous reset:** `if(reset) count<=0; else count<=count+1;` — reset does NOT happen instantly; it also waits for the next clock edge, because the whole if/else lives inside `always @(posedge clk)`.
- **Overflow/rollover is automatic, not coded.** 4 bits max = 15 (1111). Adding 1 produces a 5th bit (carry) that has nowhere to go — it's simply dropped. This is the natural consequence of finite bit-width, not a special case.

---

## Day 8 — Flags (Zero & Carry) + 4-bit Ripple Carry Adder

- **adder4bit** = 4 full adders chained, each stage's carry-out feeding the next stage's carry-in. First stage's cin is hardwired `1'b0` (no previous column exists).
- `1'b0` (constant) vs a wire/variable: a hardwired constant represents a permanent structural fact about the circuit (bit 0 NEVER has a real carry-in), not data that could vary.
- **Zero flag:** `zero_flag = ~(result[3]|result[2]|result[1]|result[0]);` (Day 8 style) or `~(|result)` (Day 11 reduction-operator style, scales to any width).
- **carry_flag = cout** (just passed through from the adder).
- **CRITICAL INSIGHT:** zero_flag can be misleading on overflow. E.g. 8+8=16 doesn't fit in 4 bits -> sum=0000 -> zero_flag=1, even though the true answer (16) is NOT zero. **Always check carry_flag alongside zero_flag** — never trust zero_flag alone when overflow is possible. This is a real, common bug class in low-level arithmetic.

---

## Day 9 — Finite State Machine (FSM)

- FSM = states (named modes) + transitions (rules for moving between them) + current state stored in a register.
- **Standard 2-block pattern:**
  - Block 1 (sequential): `always @(posedge clk)` — state register, updates ONLY at clock edges.
  - Block 2 (combinational): `always @(*)` — next-state logic, reacts instantly to current state.
- `always @(*)` = combinational always-block, re-evaluates instantly on ANY input change (the always-block equivalent of `assign`, used when logic is too complex for one line).
- `case(state) ... endcase` with a `default` branch for safety (catches undefined/invalid states).
- `parameter RED=2'b00, GREEN=2'b01, ...` — named constants, self-documenting instead of raw bit patterns.
- next_state always tracks exactly one step ahead of state — it's purely combinational (zero delay, zero memory), so it can never "skip" or get out of sync; it's recalculated instantly every time state changes.
- **MAJOR BUG HIT (Day 9):** `clk` not explicitly initialized -> stayed `x` forever -> `posedge` never fired -> `state` stuck at `xx` permanently. FIX: always add `clk = 0;` in the initial block before the toggle loop starts.

---

## Day 10 — Registers, Program Counter (PC), Accumulator

- **A "register" is just flip-flops with a job title.** Same hardware as Day 6/7, repurposed.
- **Load-enable pattern:**
  ```verilog
  always @(posedge clk) begin
      if (reset) data_out <= 0;
      else if (load) data_out <= data_in;
      // no else needed -- holding previous value IS a real hardware behavior, not a gap
  end
  ```
- **PC** = self-incrementing register (no load input) — only ever resets or increments. Doesn't need load-enable because its job (point to next instruction) never requires loading arbitrary external data in this simplified design.
- **Accumulator** = load-enable register, structurally IDENTICAL to a generic register — only port names differ. Proves CPU "special" components are often just generic hardware, renamed for context.
- Visual proof in waveform: data_in can change freely while load=0, and reg_out/acc_out simply will NOT follow — like a camera that only "takes a photo" when load=1.

---

## Day 11 — Mini CPU Datapath Capstone

### ALU design
- All 4 operations (ADD/SUB/AND/OR) are computed **simultaneously, all the time** — combinational logic has no concept of "deciding what to compute first." The opcode-driven MUX just selects which already-computed result gets routed to the output.
- **Subtraction via adder reuse:** `A - B = A + (~B) + 1` (two's complement). No separate subtractor circuit needed — same adder hardware does both jobs.
- `assign {add_cout, add_result} = a + b;` — left-side concatenation packs a 9-bit result (8-bit sum + overflow) into two separate signals in one line.
- Ternary chains (`(opcode==2'b00) ? x : (opcode==2'b01) ? y : ... : default`) implement a MUX compactly — functionally identical to explicit AND/OR gate equations, just more scalable for 4+ options.
- **Carry-out only has meaning for ADD/SUB.** AND/OR have no overflow concept — their cout is explicitly forced to `1'b0` rather than left as ambiguous/stale leftover data. Flags must be explicitly defined for every operation, even when the honest answer is "doesn't apply, = 0."

### Reduction operators
- `|result` (single `|` before a vector) = OR every bit of that vector together automatically. Scales to any width, replaces writing out `result[7]|result[6]|...` by hand.

### Named port connections
- `.port_name(signal)` style (vs positional `(a,b,c)`) — order-independent, self-documenting. Becomes essential once a module has many ports (6+ modules wired together in Day 11) — positional wiring at that scale is a silent-bug magnet.

### Moore machine concept
- Outputs depend ONLY on current state, nothing else: `assign load_a = (state==LOAD_A);`. Like 3 spotlights, only one ever lit at a time, because state can only equal one value at any instant.
- Contrast: Mealy machine = outputs depend on state AND other inputs (not used in this design).

### System-level signal validity vs meaningfulness
- A combinational signal (e.g. flags reading the ALU's live output) is ALWAYS technically valid and updating — it's never "off." But it may not be MEANINGFUL yet if the data feeding it (e.g. Register B before it's been loaded) isn't the real intended value yet. Electrically valid != semantically useful at every point in time. (Same root lesson as Day 8's zero-flag overflow trap, applied at the full-system level.)

### THE BIG BUG: Race condition (testbench vs DUT on the same clock edge)
- **Symptom:** state/registers stuck at `x` forever despite clk toggling correctly and `$monitor` showing `data_in` changing.
- **Root cause:** testbench changes a signal (e.g. `reset=0`) using `@(posedge clk)` with NO delay, at the exact same simulation instant the DUT's own `always @(posedge clk)` block reacts to that same edge. Verilog does not guarantee execution order between two blocks triggered by the same event — classic, well-documented simulation race hazard.
- **Fix options (both valid, pick either):**
  1. Add `#1` delay AFTER `@(posedge clk)` before changing any DUT-visible signal: `@(posedge clk); #1; reset = 0;`
  2. Avoid edge-aligning the change at all — use a flat `#N` delay instead of `@(posedge clk)` specifically for things like reset release, landing the change at a moment with no edge happening.
- **General rule going forward:** never change a signal that the DUT's clocked logic also reads, at the exact same instant as the triggering edge. Always either delay slightly after the edge, or land the change at a non-edge moment.

### Datapath wiring (the big picture, for interview recall)
```
Control FSM (IDLE->LOAD_A->LOAD_B->EXECUTE, loops forever)
  -> load_a, load_b, load_acc (Moore outputs, one-hot in time)
Reg A, Reg B (share the same data_in bus; FSM timing decides who actually captures it)
  -> feed ALU's a, b inputs
ALU (all 4 ops computed live; opcode-MUX selects one) -> alu_result, alu_cout
  -> Accumulator (captures result only during EXECUTE)
  -> Flags module (reads alu_result/alu_cout directly and continuously, NOT through the accumulator)
```

---

## Cross-cutting lessons (apply to ANY future Verilog/VLSI work)

1. **Always initialize every reg you drive in a testbench** (especially clk) before relying on it — uninitialized = `x`, and `x` propagates/sticks in ways that silently break simulations.
2. **Combinational logic has zero memory and zero delay** — it cannot "decide" or "wait," it just continuously reflects its current inputs. Sequential logic (clocked) is the only thing with memory.
3. **Hierarchy is the core scaling technique** in real chip design — build small, test it, then reuse it inside something bigger (half adder -> full adder -> ripple adder -> ALU).
4. **Flags/status signals can be misleading in isolation** — always check related flags together (zero + carry), and know exactly which flags are meaningful for which operations.
5. **Race conditions between testbench and DUT are a real, common class of simulation bugs** — not unique to being a beginner. The `#1`-after-edge or non-edge-aligned-change techniques are standard professional fixes.
6. **Named port connections** become necessary, not just stylistic, once you're wiring together many multi-port modules.