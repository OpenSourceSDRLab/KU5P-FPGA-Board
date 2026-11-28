//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Wed Aug  9 19:32:37 2023
//Host        : yang running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (OLED_DC_tri_o,
    OLED_RST_tri_o,
    OLED_SCL_tri_o,
    OLED_SDA_tri_o,
    clk_in1_0,
    resetn_0,
    uart_rtl_0_rxd,
    uart_rtl_0_txd);
  output [0:0]OLED_DC_tri_o;
  output [0:0]OLED_RST_tri_o;
  output [0:0]OLED_SCL_tri_o;
  output [0:0]OLED_SDA_tri_o;
  input clk_in1_0;
  input resetn_0;
  input uart_rtl_0_rxd;
  output uart_rtl_0_txd;

  wire [0:0]OLED_DC_tri_o;
  wire [0:0]OLED_RST_tri_o;
  wire [0:0]OLED_SCL_tri_o;
  wire [0:0]OLED_SDA_tri_o;
  wire clk_in1_0;
  wire resetn_0;
  wire uart_rtl_0_rxd;
  wire uart_rtl_0_txd;

  design_1 design_1_i
       (.OLED_DC_tri_o(OLED_DC_tri_o),
        .OLED_RST_tri_o(OLED_RST_tri_o),
        .OLED_SCL_tri_o(OLED_SCL_tri_o),
        .OLED_SDA_tri_o(OLED_SDA_tri_o),
        .clk_in1_0(clk_in1_0),
        .resetn_0(resetn_0),
        .uart_rtl_0_rxd(uart_rtl_0_rxd),
        .uart_rtl_0_txd(uart_rtl_0_txd));
endmodule
