# Pipelined GCD Hardware Accelerator (FPGA & HLS)

**Author:** Lara Ezzeddine

A personal hardware design project implementing a pipelined Greatest Common Divisor (GCD) accelerator in both hand-written VHDL (targeting the Nexys A7-100T FPGA) and Vivado HLS (targeting Zynq-7000).

## Project Structure

- `GCD_Pipeline_RTL/` — Vivado VHDL implementation for the Nexys A7-100T (`xc7a100tcsg324-1`):
  - `GCD_Pipeline_RTL.srcs/sources_1/new/gcd_pipeline.vhd` — Pipelined Euclidean GCD datapath and FSM
  - `GCD_Pipeline_RTL.srcs/sources_1/new/button_pulse.vhd` — Push-button debouncer and single-cycle pulse generator
  - `GCD_Pipeline_RTL.srcs/sources_1/new/gcd_top.vhd` — Top-level FPGA wrapper with switch input, result memory, and 7-segment display driver
  - `GCD_Pipeline_RTL.srcs/constrs_1/new/gcd_nexys.xdc` — Nexys A7-100T pin and clock constraints
  - `GCD_Pipeline_RTL.srcs/sim_1/new/tb_gcd_pipeline.vhd` — VHDL testbench
- `GCD_Pipeline_HLS/` — Vivado HLS implementation (`gcd_hls`) with three design-space exploration solutions (`solution1`, `solution2`, `solution3`), synthesis reports, and exported IP.
