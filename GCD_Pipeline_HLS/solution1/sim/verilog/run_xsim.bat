
call xelab xil_defaultlib.apatb_gcd_hls_top -prj gcd_hls.prj --initfile "C:/Xilinx/Vivado/2016.3/bin/../data/xsim/ip/xsim_ip.ini" --lib "ieee_proposed=./ieee_proposed" -s gcd_hls 
call xsim --noieeewarnings gcd_hls -tclbatch gcd_hls.tcl

