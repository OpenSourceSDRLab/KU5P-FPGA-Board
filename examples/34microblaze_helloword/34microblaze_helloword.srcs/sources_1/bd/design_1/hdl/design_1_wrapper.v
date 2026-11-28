//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Mon Dec  4 14:56:19 2023
//Host        : yang running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (clk_50MHz,
    reset_rtl_0);
  input clk_50MHz;
  input reset_rtl_0;

  wire clk_50MHz;
  wire reset_rtl_0;

  design_1 design_1_i
       (.clk_50MHz(clk_50MHz),
        .reset_rtl_0(reset_rtl_0));
endmodule
