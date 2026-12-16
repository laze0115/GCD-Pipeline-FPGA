############################################################
## This file is generated automatically by Vivado HLS.
## Please DO NOT edit it.
## Copyright (C) 1986-2016 Xilinx, Inc. All Rights Reserved.
############################################################
open_project GCD_Pipeline_HLS
set_top gcd_hls
add_files gcd_hls.cpp
add_files -tb tb_gcd_hls.cpp
open_solution "solution3"
set_part {xc7z020clg484-1} -tool vivado
create_clock -period 10 -name default
source "./GCD_Pipeline_HLS/solution3/directives.tcl"
csim_design
csynth_design
cosim_design
export_design -rtl verilog -format ip_catalog
