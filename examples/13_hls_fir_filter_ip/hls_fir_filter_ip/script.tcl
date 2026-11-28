############################################################
## This file is generated automatically by Vitis HLS.
## Please DO NOT edit it.
## Copyright (C) 1986-2020 Xilinx, Inc. All Rights Reserved.
############################################################
open_project 13_hls_fir_filter_ip
set_top hls_fir_filter_ip
add_files 13_hls_fir_filter_ip/hls_fir_filter_ip.cpp
add_files -tb 13_hls_fir_filter_ip/tb_main.cpp
open_solution "hls_fir_filter_ip" -flow_target vivado
set_part {xcku5p-ffvb676-2-i}
create_clock -period 10 -name default
#source "./13_hls_fir_filter_ip/hls_fir_filter_ip/directives.tcl"
csim_design
csynth_design
cosim_design
export_design -format ip_catalog
