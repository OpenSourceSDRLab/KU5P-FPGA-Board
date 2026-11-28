############################################################
## This file is generated automatically by Vitis HLS.
## Please DO NOT edit it.
## Copyright (C) 1986-2020 Xilinx, Inc. All Rights Reserved.
############################################################
open_project 12_hls_led_stream_ip
set_top hls_led_stream_ip
add_files 12_hls_led_stream_ip/hls_led_stream_ip.cpp
add_files -tb 12_hls_led_stream_ip/led_stream_hls_tb.cpp
open_solution "hls_led_stream_ip" -flow_target vivado
set_part {xcku5p-ffvb676-2-i}
create_clock -period 10 -name default
config_export -format ip_catalog -rtl verilog
#source "./12_hls_led_stream_ip/hls_led_stream_ip/directives.tcl"
csim_design
csynth_design
cosim_design
export_design -rtl verilog -format ip_catalog
