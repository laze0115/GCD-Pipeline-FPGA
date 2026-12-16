# Pipelined GCD Hardware Accelerator (VHDL & Vivado HLS)

Author: Lara Ezzeddine

A pipelined Greatest Common Divisor (GCD) hardware accelerator using the subtraction-based Euclidean algorithm. The same three-stage pipeline concept (Instruction Fetch, Execute, Write Back) is implemented in two ways so the hand-written RTL and high-level synthesis flows can be compared side by side:

- **VHDL RTL** version targeting the Digilent Nexys A7-100T FPGA
- **Vivado HLS** version targeting the Zynq-7000 SoC

Both versions compute the GCD of unsigned integer pairs using a three-stage `IF → EX → WB` pipeline architecture. The RTL version includes full board I/O (switches, debounced push buttons, 7-segment display, and status LEDs), while the HLS version explores synthesis directives across three solutions and exports an AXI4-Lite IP core.

## Features

- Three-stage pipelined Euclidean GCD datapath (`IF`, `EX`, `WB`) with `valid`/`ready` input handshaking
- 6-bit unsigned operands (`0` to `63`) in the FPGA RTL implementation, with storage for up to 3 input pairs and 3 results
- Two-stage synchronizer and 10 ms hardware debouncer (`button_pulse`) generating single-cycle button pulses
- Multiplexed two-digit hexadecimal 7-segment display for viewing computed GCD results
- 16 debug LEDs showing the active GCD value, input/result counters, display index, and completion flags
- Self-checking VHDL testbench verifying three test pairs and result cycling
- Vivado HLS implementation (`gcd_hls`) with three design-space exploration solutions (`pipeline`, `dataflow`, `inline`), synthesis reports, and exported Verilog/VHDL IP with C drivers

## Hardware and Software Requirements

- Digilent Nexys A7-100T FPGA board (`xc7a100tcsg324-1`) — for the RTL version
- Micro-USB cable (programming and power)
- Xilinx Vivado (project created with Vivado 2016.3)
- Xilinx Vivado HLS (for opening or re-synthesizing the HLS solutions targeting `xc7z020clg484-1`)

## Repository Layout

The repository contains two projects:

- `GCD_Pipeline_RTL/`: Vivado VHDL project for the Nexys A7-100T
- `GCD_Pipeline_HLS/`: Vivado HLS project with three synthesis solutions

`GCD_Pipeline_RTL/` contains:

- `GCD_Pipeline_RTL.xpr`: Vivado project file
- `GCD_Pipeline_RTL.srcs/sources_1/new/gcd_pipeline.vhd`: 3-stage pipelined GCD core (`IF`, `EX`, `WB`)
- `GCD_Pipeline_RTL.srcs/sources_1/new/button_pulse.vhd`: synchronizer, debouncer, and rising-edge pulse generator
- `GCD_Pipeline_RTL.srcs/sources_1/new/gcd_top.vhd`: top-level board wrapper, 3-entry input/result memory, 7-segment driver, and LED mapping
- `GCD_Pipeline_RTL.srcs/constrs_1/new/gcd_nexys.xdc`: Nexys A7-100T clock and pin constraints
- `GCD_Pipeline_RTL.srcs/sim_1/new/tb_gcd_pipeline.vhd`: self-checking VHDL testbench for `gcd_top`

`GCD_Pipeline_HLS/` contains:

- `vivado_hls.app`: Vivado HLS project definition (`top = gcd_hls`)
- `solution1/`: loop-pipelined solution (`syn/` reports & RTL, `impl/` exported AXI4-Lite IP and drivers)
- `solution2/`: dataflow solution (`syn/` reports & RTL)
- `solution3/`: inlined-function solution (`syn/` reports & RTL)

## Pipeline Architecture

The VHDL core (`gcd_pipeline.vhd`) splits GCD computation into three stages driven by a 100 MHz clock:

| Stage | Name              | Role                                                                                   |
|-------|-------------------|----------------------------------------------------------------------------------------|
| IF    | Instruction Fetch | Latches 6-bit `a_in` and `b_in` when `pair_valid = '1'` and `if_valid = '0'`; drives `pair_ready` |
| EX    | Execute           | Runs the subtraction-based Euclidean FSM (`EX_IDLE`, `EX_CHECK`, `EX_SUB_A`, `EX_SUB_B`, `EX_WRITE`) |
| WB    | Write Back        | Registers the final 6-bit `result_out` and asserts a single-cycle `result_valid` pulse |

**Data Flow (`gcd_top.vhd`):**

- Pressing `BTNC` stores a pair `(A, B)` from `sw[5:0]` and `sw[11:6]` into `a_mem` and `b_mem` (up to 3 pairs).
- Whenever `sent_count < saved_count`, `gcd_top` asserts `pair_valid` and feeds the next stored pair into `gcd_pipeline` as soon as `pair_ready` is high.
- Each `result_valid` pulse writes `result_value` into `answer_mem` and increments `answer_count`.
- Pressing `BTNR` increments `display_index` to cycle through completed results on the 7-segment display and LEDs.

## Differences Between the 2 Implementations

| Item               | VHDL RTL (`GCD_Pipeline_RTL`)         | Vivado HLS (`GCD_Pipeline_HLS`)                     |
|--------------------|---------------------------------------|-----------------------------------------------------|
| Target Device      | Artix-7 (`xc7a100tcsg324-1`)          | Zynq-7000 (`xc7z020clg484-1`)                       |
| Clock              | 100 MHz (10 ns period)                | 100 MHz (10 ns period)                              |
| Interface          | Switches, buttons, 7-seg, LEDs        | AXI4-Lite slave (`CTRL_s_axi`) + internal FIFOs     |
| Stage Modules      | Single RTL architecture (`gcd_pipeline`) | `stage_if`, `stage_ex`, `stage_wb`               |
| Exploration        | Fixed hand-written FSM                | 3 solutions (`pipeline`, `dataflow`, `inline`)      |

### HLS Solutions

| Solution    | Directive Applied                                 | Exported IP |
|-------------|---------------------------------------------------|-------------|
| `solution1` | `set_directive_pipeline "calculate_gcd/GCD_LOOP"` | Yes (`impl/ip/`) |
| `solution2` | `set_directive_dataflow "gcd_hls"`                | No          |
| `solution3` | `set_directive_inline "calculate_gcd"`            | No          |

## Building and Running

### VHDL RTL (Vivado)

1. Open `GCD_Pipeline_RTL/GCD_Pipeline_RTL.xpr` in Vivado.
2. To run behavioral simulation, click **Run Simulation > Run Behavioral Simulation**. The testbench (`tb_gcd_pipeline.vhd`) verifies `GCD(63, 1) = 1`, `GCD(56, 42) = 14`, and `GCD(63, 27) = 9`, then checks `BTNR` result cycling and wrap-around.
3. To deploy to the Nexys A7-100T, run **Run Synthesis**, **Run Implementation**, and **Generate Bitstream**.
4. Open **Hardware Manager**, connect the board over USB, and program the device with the generated `.bit` file.

### Vivado HLS

1. Open `GCD_Pipeline_HLS/` in Vivado HLS (or run `vivado_hls -f solution1/script.tcl` from the project directory).
2. Inspect the synthesis reports in `solution*/syn/report/` and generated Verilog/VHDL in `solution*/syn/`.

## Operating the FPGA Design

**Inputs:**

| Control        | Function                                            |
|----------------|-----------------------------------------------------|
| `SW[5:0]`      | 6-bit unsigned input `A` (`0`–`63`)                 |
| `SW[11:6]`     | 6-bit unsigned input `B` (`0`–`63`)                 |
| `BTNC`         | Save the current `(A, B)` pair (up to 3 pairs)      |
| `BTNR`         | Cycle through completed GCD results                 |
| `BTND`         | Reset all stored inputs, results, and counters      |

**Outputs:**

- **7-Segment Display (`AN[1:0]`, `SEG[6:0]`):** Displays the currently selected GCD result as a 2-digit hexadecimal value (`00`–`3F`), multiplexed at 2 kHz (`SCAN_CYCLES = 50000`).
- **LEDs (`LED[15:0]`):**
  - `LED[5:0]`: binary value of the currently displayed GCD result
  - `LED[7:6]`: number of saved input pairs (`0`–`3`)
  - `LED[9:8]`: number of completed GCD calculations (`0`–`3`)
  - `LED[11:10]`: currently selected result index (`0`–`2`)
  - `LED[14]`: on when all 3 input pairs have been saved
  - `LED[15]`: on when all 3 GCD calculations are complete
