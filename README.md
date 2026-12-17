# Basys 3 Mini ALU

A mini arithmetic logic unit (ALU) written in SystemVerilog and implemented on a Digilent Basys 3 FPGA board. Built for IEEE at UCLA's Digital Audio Visualizer (DAV) team, Lab 001: "Beep Boop."

<!-- TODO: Add a photo or short GIF of the board running here. -->
<!-- ![Mini ALU running on the Basys 3](docs/images/board-demo.jpg) -->

## What it does

The design takes two 4-bit operands from the board switches, performs a selected operation, and shows the result as a decimal number on the Basys 3 seven-segment display.

Two select switches choose the operation:

| `operation` | `sign` | Result |
| --- | --- | --- |
| 0 | 0 | `op1 + op2` (add) |
| 0 | 1 | `op1 - op2` (subtract) |
| 1 | 0 | `op1 << op2` (shift left) |
| 1 | 1 | `op1 >> op2` (shift right) |

The result is carried as a 20-bit value into the display path, so a left shift can produce a value far larger than the 4-bit inputs (for example, `15 << 15 = 491520`, shown as its lowest four decimal digits).

Switch mapping on the Basys 3:

| Switches | Function |
| --- | --- |
| SW15–SW12 | `op1[3:0]` (first operand) |
| SW11 | `operation` |
| SW10 | `sign` |
| SW9–SW6 | `op2[3:0]` (second operand / shift amount) |
| SW5–SW0 | unused |

## Architecture

```mermaid
flowchart LR
    SW[Board switches<br/>two 4-bit operands + select] --> ALU[miniALU<br/>combinational ALU]
    ALU -->|20-bit result| ENC[displayEncoder<br/>binary to 4 decimal digits]
    ENC --> SEG[sevenSegDigit<br/>active-low segment encoding]
    SEG --> DRV[seg_driver<br/>display multiplexing]
    DRV --> SSD[Basys 3 seven-segment display]
```

`calculator_top` integrates the modules above and connects them to the board pins through the constraints file.

## Modules

| Module | Description |
| --- | --- |
| `miniALU` | Combinational ALU (`always_comb`) implementing add, subtract, and left/right shift on two 4-bit operands, producing a 20-bit result. |
| `displayEncoder` | Converts the 20-bit binary result into four decimal digits for display. |
| `sevenSegDigit` | Encodes a decimal digit into active-low seven-segment signals using a `case` construct. |
| `calculator_top` | Top-level module wiring the ALU and display path to the Basys 3 switches and display. |
| `seg_driver` | Seven-segment display driver provided with the lab. |

## Verification

The ALU and display modules were validated in Vivado simulation using the lab-provided testbenches (`miniALU_tb` and `display_tb`), then synthesized, implemented, and programmed onto the Basys 3. The working design was demonstrated on hardware and checked off in person by the DAV leads.

I also wrote a self-checking testbench (`tb/miniALU_selfcheck_tb.sv`) with an independent golden model. Since the input space is small, it checks all 1024 combinations of operands, operation, and sign exhaustively, compares each result automatically (including `X`/`Z` detection via case inequality), and reports a single PASS/FAIL verdict. Run in Vivado behavioral simulation, it reports: `PASS: all 1024 checks passed`.

On hardware, I programmed the Basys 3 with the generated bitstream and verified each operation on the seven-segment display:

| `op1` | `op2` | `operation` | `sign` | Expected | Displayed |
| --- | --- | --- | --- | --- | --- |
| 10 | 15 | 0 | 0 | 10 + 15 = 25 | 0025 |
| 3 | 2 | 0 | 1 | 3 - 2 = 1 | 0001 |
| 1 | 8 | 1 | 0 | 1 << 8 = 256 | 0256 |
| 12 | 2 | 1 | 1 | 12 >> 2 = 3 | 0003 |

<!-- TODO: Add a simulation waveform screenshot here. -->
<!-- ![Simulation waveform](docs/images/simulation.png) -->

## Repository layout

```
src/            SystemVerilog sources (miniALU, displayEncoder, sevenSegDigit, calculator_top, seg_driver)
tb/             Testbenches (lab-provided, plus my self-checking miniALU testbench)
constraints/    Basys 3 pin constraints (basys3.xdc)
docs/images/    Board photo and simulation screenshots
```

## Running it

1. Open the project in Vivado (or create a new project targeting the Basys 3 / Artix-7 XC7A35T).
2. Add the SystemVerilog sources in `src/` and the constraints in `constraints/`.
3. Set `calculator_top` as the top module.
4. Run synthesis and implementation, generate the bitstream, and program the board.
5. Set the operands and operation on the switches and read the result on the display.

## What I learned

- Writing combinational logic in SystemVerilog with `always_comb`, and why complete sensitivity / default assignments matter for avoiding inferred latches.
- How operand widths propagate through an expression, and why widening the result to 20 bits matters for large left shifts.
- Converting a binary result to decimal digits and driving a multiplexed seven-segment display with active-low segment encoding.
- The full FPGA flow in Vivado: simulation, synthesis, pin constraints, bitstream generation, and programming real hardware.

## Future work

- Extend self-checking verification to the display path (encoder + seven-segment encoding).
- Add overflow / sign indication on the board LEDs.

## Attribution

Built as part of IEEE at UCLA DAV Lab 001. The `seg_driver` module and the `miniALU_tb` / `display_tb` testbenches were provided with the lab; the ALU, display encoder, seven-segment digit encoder, and top-level integration are my work.
