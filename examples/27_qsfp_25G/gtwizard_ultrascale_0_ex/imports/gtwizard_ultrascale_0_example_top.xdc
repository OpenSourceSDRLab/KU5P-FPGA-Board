#------------------------------------------------------------------------------
#  (c) Copyright 2013-2018 Xilinx, Inc. All rights reserved.
#
#  This file contains confidential and proprietary information
#  of Xilinx, Inc. and is protected under U.S. and
#  international copyright and other intellectual property
#  laws.
#
#  DISCLAIMER
#  This disclaimer is not a license and does not grant any
#  rights to the materials distributed herewith. Except as
#  otherwise provided in a valid license issued to you by
#  Xilinx, and to the maximum extent permitted by applicable
#  law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
#  WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
#  AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
#  BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
#  INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
#  (2) Xilinx shall not be liable (whether in contract or tort,
#  including negligence, or under any other theory of
#  liability) for any loss or damage of any kind or nature
#  related to, arising under or in connection with these
#  materials, including for any direct, or any indirect,
#  special, incidental, or consequential loss or damage
#  (including loss of data, profits, goodwill, or any type of
#  loss or damage suffered as a result of any action brought
#  by a third party) even if such damage or loss was
#  reasonably foreseeable or Xilinx had been advised of the
#  possibility of the same.
#
#  CRITICAL APPLICATIONS
#  Xilinx products are not designed or intended to be fail-
#  safe, or for use in any application requiring fail-safe
#  performance, such as life-support or safety devices or
#  systems, Class III medical devices, nuclear facilities,
#  applications related to the deployment of airbags, or any
#  other applications that could lead to death, personal
#  injury, or severe property or environmental damage
#  (individually and collectively, "Critical
#  Applications"). Customer assumes the sole risk and
#  liability of any use of Xilinx products in Critical
#  Applications, subject only to applicable laws and
#  regulations governing limitations on product liability.
#
#  THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
#  PART OF THIS FILE AT ALL TIMES.
#------------------------------------------------------------------------------


# UltraScale FPGAs Transceivers Wizard IP example design-level XDC file
# ----------------------------------------------------------------------------------------------------------------------

# Location constraints for differential reference clock buffers
# Note: the IP core-level XDC constrains the transceiver channel data pin locations
# ----------------------------------------------------------------------------------------------------------------------
set_property PACKAGE_PIN V6 [get_ports mgtrefclk0_x0y1_n]
set_property PACKAGE_PIN V7 [get_ports mgtrefclk0_x0y1_p]

# Location constraints for other example design top-level ports
# Note: uncomment the following set_property constraints and replace "<>" with appropriate pin locations for your board
# ----------------------------------------------------------------------------------------------------------------------
#set_property package_pin <> [get_ports hb_gtwiz_reset_clk_freerun_in]
#set_property iostandard  <> [get_ports hb_gtwiz_reset_clk_freerun_in]

#set_property package_pin <> [get_ports hb_gtwiz_reset_all_in]
#set_property iostandard  <> [get_ports hb_gtwiz_reset_all_in]

#set_property package_pin <> [get_ports link_down_latched_reset_in]
#set_property iostandard  <> [get_ports link_down_latched_reset_in]

#set_property package_pin <> [get_ports link_status_out]
#set_property iostandard  <> [get_ports link_status_out]

#set_property package_pin <> [get_ports link_down_latched_out]
#set_property iostandard  <> [get_ports link_down_latched_out]

# Clock constraints for clocks provided as inputs to the core
# Note: the IP core-level XDC constrains clocks produced by the core, which drive user clocks via helper blocks
# ----------------------------------------------------------------------------------------------------------------------
create_clock -period 20.000 -name clk_freerun [get_ports hb_gtwiz_reset_clk_freerun_in]
create_clock -period 6.400 -name clk_mgtrefclk0_x0y1_p [get_ports mgtrefclk0_x0y1_p]

# False path constraints
# ----------------------------------------------------------------------------------------------------------------------
set_false_path -to [get_cells -hierarchical -filter {NAME =~ *bit_synchronizer*inst/i_in_meta_reg}] -quiet
##set_false_path -to [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_*_reg}] -quiet
set_false_path -to [get_pins -filter REF_PIN_NAME=~*D -of_objects [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_meta*}]] -quiet
set_false_path -to [get_pins -filter REF_PIN_NAME=~*PRE -of_objects [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_meta*}]] -quiet
set_false_path -to [get_pins -filter REF_PIN_NAME=~*PRE -of_objects [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_sync1*}]] -quiet
set_false_path -to [get_pins -filter REF_PIN_NAME=~*PRE -of_objects [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_sync2*}]] -quiet
set_false_path -to [get_pins -filter REF_PIN_NAME=~*PRE -of_objects [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_sync3*}]] -quiet
set_false_path -to [get_pins -filter REF_PIN_NAME=~*PRE -of_objects [get_cells -hierarchical -filter {NAME =~ *reset_synchronizer*inst/rst_in_out*}]] -quiet


set_false_path -to [get_cells -hierarchical -filter {NAME =~ *gtwiz_userclk_tx_inst/*gtwiz_userclk_tx_active_*_reg}] -quiet
set_false_path -to [get_cells -hierarchical -filter {NAME =~ *gtwiz_userclk_rx_inst/*gtwiz_userclk_rx_active_*_reg}] -quiet

set_property IOSTANDARD LVCMOS33 [get_ports qsfp_lpmode]
set_property IOSTANDARD LVCMOS33 [get_ports qsfp_resetn]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]
set_property IOSTANDARD LVCMOS18 [get_ports hb_gtwiz_reset_clk_freerun_in]
set_property IOSTANDARD LVCMOS33 [get_ports link_down_latched_out]
set_property IOSTANDARD LVCMOS33 [get_ports link_status_out]
set_property PACKAGE_PIN AF14 [get_ports rst_n]
set_property PACKAGE_PIN AE13 [get_ports qsfp_resetn]
set_property PACKAGE_PIN W14 [get_ports qsfp_lpmode]
set_property PACKAGE_PIN K10 [get_ports link_status_out]
set_property PACKAGE_PIN K9 [get_ports link_down_latched_out]
set_property PACKAGE_PIN E18 [get_ports hb_gtwiz_reset_clk_freerun_in]
set_property PACKAGE_PIN Y2 [get_ports ch0_gtyrxp_in]
set_property PACKAGE_PIN V2 [get_ports ch1_gtyrxp_in]
set_property PACKAGE_PIN T2 [get_ports ch2_gtyrxp_in]
set_property PACKAGE_PIN P2 [get_ports ch3_gtyrxp_in]

create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 4 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER true [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL true [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list {example_wrapper_inst/gtwiz_userclk_rx_inst/rxusrclk2_in[0]}]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 64 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {example_stimulus_inst3/txdata_out[0]} {example_stimulus_inst3/txdata_out[1]} {example_stimulus_inst3/txdata_out[2]} {example_stimulus_inst3/txdata_out[3]} {example_stimulus_inst3/txdata_out[4]} {example_stimulus_inst3/txdata_out[5]} {example_stimulus_inst3/txdata_out[6]} {example_stimulus_inst3/txdata_out[7]} {example_stimulus_inst3/txdata_out[8]} {example_stimulus_inst3/txdata_out[9]} {example_stimulus_inst3/txdata_out[10]} {example_stimulus_inst3/txdata_out[11]} {example_stimulus_inst3/txdata_out[12]} {example_stimulus_inst3/txdata_out[13]} {example_stimulus_inst3/txdata_out[14]} {example_stimulus_inst3/txdata_out[15]} {example_stimulus_inst3/txdata_out[16]} {example_stimulus_inst3/txdata_out[17]} {example_stimulus_inst3/txdata_out[18]} {example_stimulus_inst3/txdata_out[19]} {example_stimulus_inst3/txdata_out[20]} {example_stimulus_inst3/txdata_out[21]} {example_stimulus_inst3/txdata_out[22]} {example_stimulus_inst3/txdata_out[23]} {example_stimulus_inst3/txdata_out[24]} {example_stimulus_inst3/txdata_out[25]} {example_stimulus_inst3/txdata_out[26]} {example_stimulus_inst3/txdata_out[27]} {example_stimulus_inst3/txdata_out[28]} {example_stimulus_inst3/txdata_out[29]} {example_stimulus_inst3/txdata_out[30]} {example_stimulus_inst3/txdata_out[31]} {example_stimulus_inst3/txdata_out[32]} {example_stimulus_inst3/txdata_out[33]} {example_stimulus_inst3/txdata_out[34]} {example_stimulus_inst3/txdata_out[35]} {example_stimulus_inst3/txdata_out[36]} {example_stimulus_inst3/txdata_out[37]} {example_stimulus_inst3/txdata_out[38]} {example_stimulus_inst3/txdata_out[39]} {example_stimulus_inst3/txdata_out[40]} {example_stimulus_inst3/txdata_out[41]} {example_stimulus_inst3/txdata_out[42]} {example_stimulus_inst3/txdata_out[43]} {example_stimulus_inst3/txdata_out[44]} {example_stimulus_inst3/txdata_out[45]} {example_stimulus_inst3/txdata_out[46]} {example_stimulus_inst3/txdata_out[47]} {example_stimulus_inst3/txdata_out[48]} {example_stimulus_inst3/txdata_out[49]} {example_stimulus_inst3/txdata_out[50]} {example_stimulus_inst3/txdata_out[51]} {example_stimulus_inst3/txdata_out[52]} {example_stimulus_inst3/txdata_out[53]} {example_stimulus_inst3/txdata_out[54]} {example_stimulus_inst3/txdata_out[55]} {example_stimulus_inst3/txdata_out[56]} {example_stimulus_inst3/txdata_out[57]} {example_stimulus_inst3/txdata_out[58]} {example_stimulus_inst3/txdata_out[59]} {example_stimulus_inst3/txdata_out[60]} {example_stimulus_inst3/txdata_out[61]} {example_stimulus_inst3/txdata_out[62]} {example_stimulus_inst3/txdata_out[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 6 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {example_stimulus_inst3/txheader_out[0]} {example_stimulus_inst3/txheader_out[1]} {example_stimulus_inst3/txheader_out[2]} {example_stimulus_inst3/txheader_out[3]} {example_stimulus_inst3/txheader_out[4]} {example_stimulus_inst3/txheader_out[5]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe2]
set_property port_width 64 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list {example_stimulus_inst0/txdata_out[0]} {example_stimulus_inst0/txdata_out[1]} {example_stimulus_inst0/txdata_out[2]} {example_stimulus_inst0/txdata_out[3]} {example_stimulus_inst0/txdata_out[4]} {example_stimulus_inst0/txdata_out[5]} {example_stimulus_inst0/txdata_out[6]} {example_stimulus_inst0/txdata_out[7]} {example_stimulus_inst0/txdata_out[8]} {example_stimulus_inst0/txdata_out[9]} {example_stimulus_inst0/txdata_out[10]} {example_stimulus_inst0/txdata_out[11]} {example_stimulus_inst0/txdata_out[12]} {example_stimulus_inst0/txdata_out[13]} {example_stimulus_inst0/txdata_out[14]} {example_stimulus_inst0/txdata_out[15]} {example_stimulus_inst0/txdata_out[16]} {example_stimulus_inst0/txdata_out[17]} {example_stimulus_inst0/txdata_out[18]} {example_stimulus_inst0/txdata_out[19]} {example_stimulus_inst0/txdata_out[20]} {example_stimulus_inst0/txdata_out[21]} {example_stimulus_inst0/txdata_out[22]} {example_stimulus_inst0/txdata_out[23]} {example_stimulus_inst0/txdata_out[24]} {example_stimulus_inst0/txdata_out[25]} {example_stimulus_inst0/txdata_out[26]} {example_stimulus_inst0/txdata_out[27]} {example_stimulus_inst0/txdata_out[28]} {example_stimulus_inst0/txdata_out[29]} {example_stimulus_inst0/txdata_out[30]} {example_stimulus_inst0/txdata_out[31]} {example_stimulus_inst0/txdata_out[32]} {example_stimulus_inst0/txdata_out[33]} {example_stimulus_inst0/txdata_out[34]} {example_stimulus_inst0/txdata_out[35]} {example_stimulus_inst0/txdata_out[36]} {example_stimulus_inst0/txdata_out[37]} {example_stimulus_inst0/txdata_out[38]} {example_stimulus_inst0/txdata_out[39]} {example_stimulus_inst0/txdata_out[40]} {example_stimulus_inst0/txdata_out[41]} {example_stimulus_inst0/txdata_out[42]} {example_stimulus_inst0/txdata_out[43]} {example_stimulus_inst0/txdata_out[44]} {example_stimulus_inst0/txdata_out[45]} {example_stimulus_inst0/txdata_out[46]} {example_stimulus_inst0/txdata_out[47]} {example_stimulus_inst0/txdata_out[48]} {example_stimulus_inst0/txdata_out[49]} {example_stimulus_inst0/txdata_out[50]} {example_stimulus_inst0/txdata_out[51]} {example_stimulus_inst0/txdata_out[52]} {example_stimulus_inst0/txdata_out[53]} {example_stimulus_inst0/txdata_out[54]} {example_stimulus_inst0/txdata_out[55]} {example_stimulus_inst0/txdata_out[56]} {example_stimulus_inst0/txdata_out[57]} {example_stimulus_inst0/txdata_out[58]} {example_stimulus_inst0/txdata_out[59]} {example_stimulus_inst0/txdata_out[60]} {example_stimulus_inst0/txdata_out[61]} {example_stimulus_inst0/txdata_out[62]} {example_stimulus_inst0/txdata_out[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe3]
set_property port_width 6 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list {example_stimulus_inst0/txheader_out[0]} {example_stimulus_inst0/txheader_out[1]} {example_stimulus_inst0/txheader_out[2]} {example_stimulus_inst0/txheader_out[3]} {example_stimulus_inst0/txheader_out[4]} {example_stimulus_inst0/txheader_out[5]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe4]
set_property port_width 7 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list {example_stimulus_inst3/txsequence_out[0]} {example_stimulus_inst3/txsequence_out[1]} {example_stimulus_inst3/txsequence_out[2]} {example_stimulus_inst3/txsequence_out[3]} {example_stimulus_inst3/txsequence_out[4]} {example_stimulus_inst3/txsequence_out[5]} {example_stimulus_inst3/txsequence_out[6]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe5]
set_property port_width 7 [get_debug_ports u_ila_0/probe5]
connect_debug_port u_ila_0/probe5 [get_nets [list {example_stimulus_inst0/txsequence_out[0]} {example_stimulus_inst0/txsequence_out[1]} {example_stimulus_inst0/txsequence_out[2]} {example_stimulus_inst0/txsequence_out[3]} {example_stimulus_inst0/txsequence_out[4]} {example_stimulus_inst0/txsequence_out[5]} {example_stimulus_inst0/txsequence_out[6]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe6]
set_property port_width 64 [get_debug_ports u_ila_0/probe6]
connect_debug_port u_ila_0/probe6 [get_nets [list {example_stimulus_inst1/txdata_out[0]} {example_stimulus_inst1/txdata_out[1]} {example_stimulus_inst1/txdata_out[2]} {example_stimulus_inst1/txdata_out[3]} {example_stimulus_inst1/txdata_out[4]} {example_stimulus_inst1/txdata_out[5]} {example_stimulus_inst1/txdata_out[6]} {example_stimulus_inst1/txdata_out[7]} {example_stimulus_inst1/txdata_out[8]} {example_stimulus_inst1/txdata_out[9]} {example_stimulus_inst1/txdata_out[10]} {example_stimulus_inst1/txdata_out[11]} {example_stimulus_inst1/txdata_out[12]} {example_stimulus_inst1/txdata_out[13]} {example_stimulus_inst1/txdata_out[14]} {example_stimulus_inst1/txdata_out[15]} {example_stimulus_inst1/txdata_out[16]} {example_stimulus_inst1/txdata_out[17]} {example_stimulus_inst1/txdata_out[18]} {example_stimulus_inst1/txdata_out[19]} {example_stimulus_inst1/txdata_out[20]} {example_stimulus_inst1/txdata_out[21]} {example_stimulus_inst1/txdata_out[22]} {example_stimulus_inst1/txdata_out[23]} {example_stimulus_inst1/txdata_out[24]} {example_stimulus_inst1/txdata_out[25]} {example_stimulus_inst1/txdata_out[26]} {example_stimulus_inst1/txdata_out[27]} {example_stimulus_inst1/txdata_out[28]} {example_stimulus_inst1/txdata_out[29]} {example_stimulus_inst1/txdata_out[30]} {example_stimulus_inst1/txdata_out[31]} {example_stimulus_inst1/txdata_out[32]} {example_stimulus_inst1/txdata_out[33]} {example_stimulus_inst1/txdata_out[34]} {example_stimulus_inst1/txdata_out[35]} {example_stimulus_inst1/txdata_out[36]} {example_stimulus_inst1/txdata_out[37]} {example_stimulus_inst1/txdata_out[38]} {example_stimulus_inst1/txdata_out[39]} {example_stimulus_inst1/txdata_out[40]} {example_stimulus_inst1/txdata_out[41]} {example_stimulus_inst1/txdata_out[42]} {example_stimulus_inst1/txdata_out[43]} {example_stimulus_inst1/txdata_out[44]} {example_stimulus_inst1/txdata_out[45]} {example_stimulus_inst1/txdata_out[46]} {example_stimulus_inst1/txdata_out[47]} {example_stimulus_inst1/txdata_out[48]} {example_stimulus_inst1/txdata_out[49]} {example_stimulus_inst1/txdata_out[50]} {example_stimulus_inst1/txdata_out[51]} {example_stimulus_inst1/txdata_out[52]} {example_stimulus_inst1/txdata_out[53]} {example_stimulus_inst1/txdata_out[54]} {example_stimulus_inst1/txdata_out[55]} {example_stimulus_inst1/txdata_out[56]} {example_stimulus_inst1/txdata_out[57]} {example_stimulus_inst1/txdata_out[58]} {example_stimulus_inst1/txdata_out[59]} {example_stimulus_inst1/txdata_out[60]} {example_stimulus_inst1/txdata_out[61]} {example_stimulus_inst1/txdata_out[62]} {example_stimulus_inst1/txdata_out[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe7]
set_property port_width 6 [get_debug_ports u_ila_0/probe7]
connect_debug_port u_ila_0/probe7 [get_nets [list {example_stimulus_inst1/txheader_out[0]} {example_stimulus_inst1/txheader_out[1]} {example_stimulus_inst1/txheader_out[2]} {example_stimulus_inst1/txheader_out[3]} {example_stimulus_inst1/txheader_out[4]} {example_stimulus_inst1/txheader_out[5]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe8]
set_property port_width 7 [get_debug_ports u_ila_0/probe8]
connect_debug_port u_ila_0/probe8 [get_nets [list {example_stimulus_inst1/txsequence_out[0]} {example_stimulus_inst1/txsequence_out[1]} {example_stimulus_inst1/txsequence_out[2]} {example_stimulus_inst1/txsequence_out[3]} {example_stimulus_inst1/txsequence_out[4]} {example_stimulus_inst1/txsequence_out[5]} {example_stimulus_inst1/txsequence_out[6]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe9]
set_property port_width 7 [get_debug_ports u_ila_0/probe9]
connect_debug_port u_ila_0/probe9 [get_nets [list {example_stimulus_inst2/txsequence_out[0]} {example_stimulus_inst2/txsequence_out[1]} {example_stimulus_inst2/txsequence_out[2]} {example_stimulus_inst2/txsequence_out[3]} {example_stimulus_inst2/txsequence_out[4]} {example_stimulus_inst2/txsequence_out[5]} {example_stimulus_inst2/txsequence_out[6]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe10]
set_property port_width 64 [get_debug_ports u_ila_0/probe10]
connect_debug_port u_ila_0/probe10 [get_nets [list {example_stimulus_inst2/txdata_out[0]} {example_stimulus_inst2/txdata_out[1]} {example_stimulus_inst2/txdata_out[2]} {example_stimulus_inst2/txdata_out[3]} {example_stimulus_inst2/txdata_out[4]} {example_stimulus_inst2/txdata_out[5]} {example_stimulus_inst2/txdata_out[6]} {example_stimulus_inst2/txdata_out[7]} {example_stimulus_inst2/txdata_out[8]} {example_stimulus_inst2/txdata_out[9]} {example_stimulus_inst2/txdata_out[10]} {example_stimulus_inst2/txdata_out[11]} {example_stimulus_inst2/txdata_out[12]} {example_stimulus_inst2/txdata_out[13]} {example_stimulus_inst2/txdata_out[14]} {example_stimulus_inst2/txdata_out[15]} {example_stimulus_inst2/txdata_out[16]} {example_stimulus_inst2/txdata_out[17]} {example_stimulus_inst2/txdata_out[18]} {example_stimulus_inst2/txdata_out[19]} {example_stimulus_inst2/txdata_out[20]} {example_stimulus_inst2/txdata_out[21]} {example_stimulus_inst2/txdata_out[22]} {example_stimulus_inst2/txdata_out[23]} {example_stimulus_inst2/txdata_out[24]} {example_stimulus_inst2/txdata_out[25]} {example_stimulus_inst2/txdata_out[26]} {example_stimulus_inst2/txdata_out[27]} {example_stimulus_inst2/txdata_out[28]} {example_stimulus_inst2/txdata_out[29]} {example_stimulus_inst2/txdata_out[30]} {example_stimulus_inst2/txdata_out[31]} {example_stimulus_inst2/txdata_out[32]} {example_stimulus_inst2/txdata_out[33]} {example_stimulus_inst2/txdata_out[34]} {example_stimulus_inst2/txdata_out[35]} {example_stimulus_inst2/txdata_out[36]} {example_stimulus_inst2/txdata_out[37]} {example_stimulus_inst2/txdata_out[38]} {example_stimulus_inst2/txdata_out[39]} {example_stimulus_inst2/txdata_out[40]} {example_stimulus_inst2/txdata_out[41]} {example_stimulus_inst2/txdata_out[42]} {example_stimulus_inst2/txdata_out[43]} {example_stimulus_inst2/txdata_out[44]} {example_stimulus_inst2/txdata_out[45]} {example_stimulus_inst2/txdata_out[46]} {example_stimulus_inst2/txdata_out[47]} {example_stimulus_inst2/txdata_out[48]} {example_stimulus_inst2/txdata_out[49]} {example_stimulus_inst2/txdata_out[50]} {example_stimulus_inst2/txdata_out[51]} {example_stimulus_inst2/txdata_out[52]} {example_stimulus_inst2/txdata_out[53]} {example_stimulus_inst2/txdata_out[54]} {example_stimulus_inst2/txdata_out[55]} {example_stimulus_inst2/txdata_out[56]} {example_stimulus_inst2/txdata_out[57]} {example_stimulus_inst2/txdata_out[58]} {example_stimulus_inst2/txdata_out[59]} {example_stimulus_inst2/txdata_out[60]} {example_stimulus_inst2/txdata_out[61]} {example_stimulus_inst2/txdata_out[62]} {example_stimulus_inst2/txdata_out[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe11]
set_property port_width 6 [get_debug_ports u_ila_0/probe11]
connect_debug_port u_ila_0/probe11 [get_nets [list {example_stimulus_inst2/txheader_out[0]} {example_stimulus_inst2/txheader_out[1]} {example_stimulus_inst2/txheader_out[2]} {example_stimulus_inst2/txheader_out[3]} {example_stimulus_inst2/txheader_out[4]} {example_stimulus_inst2/txheader_out[5]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe12]
set_property port_width 64 [get_debug_ports u_ila_0/probe12]
connect_debug_port u_ila_0/probe12 [get_nets [list {example_checking_inst3/rxdata_in[0]} {example_checking_inst3/rxdata_in[1]} {example_checking_inst3/rxdata_in[2]} {example_checking_inst3/rxdata_in[3]} {example_checking_inst3/rxdata_in[4]} {example_checking_inst3/rxdata_in[5]} {example_checking_inst3/rxdata_in[6]} {example_checking_inst3/rxdata_in[7]} {example_checking_inst3/rxdata_in[8]} {example_checking_inst3/rxdata_in[9]} {example_checking_inst3/rxdata_in[10]} {example_checking_inst3/rxdata_in[11]} {example_checking_inst3/rxdata_in[12]} {example_checking_inst3/rxdata_in[13]} {example_checking_inst3/rxdata_in[14]} {example_checking_inst3/rxdata_in[15]} {example_checking_inst3/rxdata_in[16]} {example_checking_inst3/rxdata_in[17]} {example_checking_inst3/rxdata_in[18]} {example_checking_inst3/rxdata_in[19]} {example_checking_inst3/rxdata_in[20]} {example_checking_inst3/rxdata_in[21]} {example_checking_inst3/rxdata_in[22]} {example_checking_inst3/rxdata_in[23]} {example_checking_inst3/rxdata_in[24]} {example_checking_inst3/rxdata_in[25]} {example_checking_inst3/rxdata_in[26]} {example_checking_inst3/rxdata_in[27]} {example_checking_inst3/rxdata_in[28]} {example_checking_inst3/rxdata_in[29]} {example_checking_inst3/rxdata_in[30]} {example_checking_inst3/rxdata_in[31]} {example_checking_inst3/rxdata_in[32]} {example_checking_inst3/rxdata_in[33]} {example_checking_inst3/rxdata_in[34]} {example_checking_inst3/rxdata_in[35]} {example_checking_inst3/rxdata_in[36]} {example_checking_inst3/rxdata_in[37]} {example_checking_inst3/rxdata_in[38]} {example_checking_inst3/rxdata_in[39]} {example_checking_inst3/rxdata_in[40]} {example_checking_inst3/rxdata_in[41]} {example_checking_inst3/rxdata_in[42]} {example_checking_inst3/rxdata_in[43]} {example_checking_inst3/rxdata_in[44]} {example_checking_inst3/rxdata_in[45]} {example_checking_inst3/rxdata_in[46]} {example_checking_inst3/rxdata_in[47]} {example_checking_inst3/rxdata_in[48]} {example_checking_inst3/rxdata_in[49]} {example_checking_inst3/rxdata_in[50]} {example_checking_inst3/rxdata_in[51]} {example_checking_inst3/rxdata_in[52]} {example_checking_inst3/rxdata_in[53]} {example_checking_inst3/rxdata_in[54]} {example_checking_inst3/rxdata_in[55]} {example_checking_inst3/rxdata_in[56]} {example_checking_inst3/rxdata_in[57]} {example_checking_inst3/rxdata_in[58]} {example_checking_inst3/rxdata_in[59]} {example_checking_inst3/rxdata_in[60]} {example_checking_inst3/rxdata_in[61]} {example_checking_inst3/rxdata_in[62]} {example_checking_inst3/rxdata_in[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe13]
set_property port_width 2 [get_debug_ports u_ila_0/probe13]
connect_debug_port u_ila_0/probe13 [get_nets [list {example_checking_inst3/rxdatavalid_in[0]} {example_checking_inst3/rxdatavalid_in[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe14]
set_property port_width 64 [get_debug_ports u_ila_0/probe14]
connect_debug_port u_ila_0/probe14 [get_nets [list {example_checking_inst0/rxdata_in[0]} {example_checking_inst0/rxdata_in[1]} {example_checking_inst0/rxdata_in[2]} {example_checking_inst0/rxdata_in[3]} {example_checking_inst0/rxdata_in[4]} {example_checking_inst0/rxdata_in[5]} {example_checking_inst0/rxdata_in[6]} {example_checking_inst0/rxdata_in[7]} {example_checking_inst0/rxdata_in[8]} {example_checking_inst0/rxdata_in[9]} {example_checking_inst0/rxdata_in[10]} {example_checking_inst0/rxdata_in[11]} {example_checking_inst0/rxdata_in[12]} {example_checking_inst0/rxdata_in[13]} {example_checking_inst0/rxdata_in[14]} {example_checking_inst0/rxdata_in[15]} {example_checking_inst0/rxdata_in[16]} {example_checking_inst0/rxdata_in[17]} {example_checking_inst0/rxdata_in[18]} {example_checking_inst0/rxdata_in[19]} {example_checking_inst0/rxdata_in[20]} {example_checking_inst0/rxdata_in[21]} {example_checking_inst0/rxdata_in[22]} {example_checking_inst0/rxdata_in[23]} {example_checking_inst0/rxdata_in[24]} {example_checking_inst0/rxdata_in[25]} {example_checking_inst0/rxdata_in[26]} {example_checking_inst0/rxdata_in[27]} {example_checking_inst0/rxdata_in[28]} {example_checking_inst0/rxdata_in[29]} {example_checking_inst0/rxdata_in[30]} {example_checking_inst0/rxdata_in[31]} {example_checking_inst0/rxdata_in[32]} {example_checking_inst0/rxdata_in[33]} {example_checking_inst0/rxdata_in[34]} {example_checking_inst0/rxdata_in[35]} {example_checking_inst0/rxdata_in[36]} {example_checking_inst0/rxdata_in[37]} {example_checking_inst0/rxdata_in[38]} {example_checking_inst0/rxdata_in[39]} {example_checking_inst0/rxdata_in[40]} {example_checking_inst0/rxdata_in[41]} {example_checking_inst0/rxdata_in[42]} {example_checking_inst0/rxdata_in[43]} {example_checking_inst0/rxdata_in[44]} {example_checking_inst0/rxdata_in[45]} {example_checking_inst0/rxdata_in[46]} {example_checking_inst0/rxdata_in[47]} {example_checking_inst0/rxdata_in[48]} {example_checking_inst0/rxdata_in[49]} {example_checking_inst0/rxdata_in[50]} {example_checking_inst0/rxdata_in[51]} {example_checking_inst0/rxdata_in[52]} {example_checking_inst0/rxdata_in[53]} {example_checking_inst0/rxdata_in[54]} {example_checking_inst0/rxdata_in[55]} {example_checking_inst0/rxdata_in[56]} {example_checking_inst0/rxdata_in[57]} {example_checking_inst0/rxdata_in[58]} {example_checking_inst0/rxdata_in[59]} {example_checking_inst0/rxdata_in[60]} {example_checking_inst0/rxdata_in[61]} {example_checking_inst0/rxdata_in[62]} {example_checking_inst0/rxdata_in[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe15]
set_property port_width 2 [get_debug_ports u_ila_0/probe15]
connect_debug_port u_ila_0/probe15 [get_nets [list {example_checking_inst0/rxdatavalid_in[0]} {example_checking_inst0/rxdatavalid_in[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe16]
set_property port_width 64 [get_debug_ports u_ila_0/probe16]
connect_debug_port u_ila_0/probe16 [get_nets [list {example_checking_inst1/rxdata_in[0]} {example_checking_inst1/rxdata_in[1]} {example_checking_inst1/rxdata_in[2]} {example_checking_inst1/rxdata_in[3]} {example_checking_inst1/rxdata_in[4]} {example_checking_inst1/rxdata_in[5]} {example_checking_inst1/rxdata_in[6]} {example_checking_inst1/rxdata_in[7]} {example_checking_inst1/rxdata_in[8]} {example_checking_inst1/rxdata_in[9]} {example_checking_inst1/rxdata_in[10]} {example_checking_inst1/rxdata_in[11]} {example_checking_inst1/rxdata_in[12]} {example_checking_inst1/rxdata_in[13]} {example_checking_inst1/rxdata_in[14]} {example_checking_inst1/rxdata_in[15]} {example_checking_inst1/rxdata_in[16]} {example_checking_inst1/rxdata_in[17]} {example_checking_inst1/rxdata_in[18]} {example_checking_inst1/rxdata_in[19]} {example_checking_inst1/rxdata_in[20]} {example_checking_inst1/rxdata_in[21]} {example_checking_inst1/rxdata_in[22]} {example_checking_inst1/rxdata_in[23]} {example_checking_inst1/rxdata_in[24]} {example_checking_inst1/rxdata_in[25]} {example_checking_inst1/rxdata_in[26]} {example_checking_inst1/rxdata_in[27]} {example_checking_inst1/rxdata_in[28]} {example_checking_inst1/rxdata_in[29]} {example_checking_inst1/rxdata_in[30]} {example_checking_inst1/rxdata_in[31]} {example_checking_inst1/rxdata_in[32]} {example_checking_inst1/rxdata_in[33]} {example_checking_inst1/rxdata_in[34]} {example_checking_inst1/rxdata_in[35]} {example_checking_inst1/rxdata_in[36]} {example_checking_inst1/rxdata_in[37]} {example_checking_inst1/rxdata_in[38]} {example_checking_inst1/rxdata_in[39]} {example_checking_inst1/rxdata_in[40]} {example_checking_inst1/rxdata_in[41]} {example_checking_inst1/rxdata_in[42]} {example_checking_inst1/rxdata_in[43]} {example_checking_inst1/rxdata_in[44]} {example_checking_inst1/rxdata_in[45]} {example_checking_inst1/rxdata_in[46]} {example_checking_inst1/rxdata_in[47]} {example_checking_inst1/rxdata_in[48]} {example_checking_inst1/rxdata_in[49]} {example_checking_inst1/rxdata_in[50]} {example_checking_inst1/rxdata_in[51]} {example_checking_inst1/rxdata_in[52]} {example_checking_inst1/rxdata_in[53]} {example_checking_inst1/rxdata_in[54]} {example_checking_inst1/rxdata_in[55]} {example_checking_inst1/rxdata_in[56]} {example_checking_inst1/rxdata_in[57]} {example_checking_inst1/rxdata_in[58]} {example_checking_inst1/rxdata_in[59]} {example_checking_inst1/rxdata_in[60]} {example_checking_inst1/rxdata_in[61]} {example_checking_inst1/rxdata_in[62]} {example_checking_inst1/rxdata_in[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe17]
set_property port_width 2 [get_debug_ports u_ila_0/probe17]
connect_debug_port u_ila_0/probe17 [get_nets [list {example_checking_inst1/rxdatavalid_in[0]} {example_checking_inst1/rxdatavalid_in[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe18]
set_property port_width 64 [get_debug_ports u_ila_0/probe18]
connect_debug_port u_ila_0/probe18 [get_nets [list {example_checking_inst2/rxdata_in[0]} {example_checking_inst2/rxdata_in[1]} {example_checking_inst2/rxdata_in[2]} {example_checking_inst2/rxdata_in[3]} {example_checking_inst2/rxdata_in[4]} {example_checking_inst2/rxdata_in[5]} {example_checking_inst2/rxdata_in[6]} {example_checking_inst2/rxdata_in[7]} {example_checking_inst2/rxdata_in[8]} {example_checking_inst2/rxdata_in[9]} {example_checking_inst2/rxdata_in[10]} {example_checking_inst2/rxdata_in[11]} {example_checking_inst2/rxdata_in[12]} {example_checking_inst2/rxdata_in[13]} {example_checking_inst2/rxdata_in[14]} {example_checking_inst2/rxdata_in[15]} {example_checking_inst2/rxdata_in[16]} {example_checking_inst2/rxdata_in[17]} {example_checking_inst2/rxdata_in[18]} {example_checking_inst2/rxdata_in[19]} {example_checking_inst2/rxdata_in[20]} {example_checking_inst2/rxdata_in[21]} {example_checking_inst2/rxdata_in[22]} {example_checking_inst2/rxdata_in[23]} {example_checking_inst2/rxdata_in[24]} {example_checking_inst2/rxdata_in[25]} {example_checking_inst2/rxdata_in[26]} {example_checking_inst2/rxdata_in[27]} {example_checking_inst2/rxdata_in[28]} {example_checking_inst2/rxdata_in[29]} {example_checking_inst2/rxdata_in[30]} {example_checking_inst2/rxdata_in[31]} {example_checking_inst2/rxdata_in[32]} {example_checking_inst2/rxdata_in[33]} {example_checking_inst2/rxdata_in[34]} {example_checking_inst2/rxdata_in[35]} {example_checking_inst2/rxdata_in[36]} {example_checking_inst2/rxdata_in[37]} {example_checking_inst2/rxdata_in[38]} {example_checking_inst2/rxdata_in[39]} {example_checking_inst2/rxdata_in[40]} {example_checking_inst2/rxdata_in[41]} {example_checking_inst2/rxdata_in[42]} {example_checking_inst2/rxdata_in[43]} {example_checking_inst2/rxdata_in[44]} {example_checking_inst2/rxdata_in[45]} {example_checking_inst2/rxdata_in[46]} {example_checking_inst2/rxdata_in[47]} {example_checking_inst2/rxdata_in[48]} {example_checking_inst2/rxdata_in[49]} {example_checking_inst2/rxdata_in[50]} {example_checking_inst2/rxdata_in[51]} {example_checking_inst2/rxdata_in[52]} {example_checking_inst2/rxdata_in[53]} {example_checking_inst2/rxdata_in[54]} {example_checking_inst2/rxdata_in[55]} {example_checking_inst2/rxdata_in[56]} {example_checking_inst2/rxdata_in[57]} {example_checking_inst2/rxdata_in[58]} {example_checking_inst2/rxdata_in[59]} {example_checking_inst2/rxdata_in[60]} {example_checking_inst2/rxdata_in[61]} {example_checking_inst2/rxdata_in[62]} {example_checking_inst2/rxdata_in[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe19]
set_property port_width 2 [get_debug_ports u_ila_0/probe19]
connect_debug_port u_ila_0/probe19 [get_nets [list {example_checking_inst2/rxdatavalid_in[0]} {example_checking_inst2/rxdatavalid_in[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe20]
set_property port_width 1 [get_debug_ports u_ila_0/probe20]
connect_debug_port u_ila_0/probe20 [get_nets [list example_checking_inst2/gtwiz_userclk_rx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe21]
set_property port_width 1 [get_debug_ports u_ila_0/probe21]
connect_debug_port u_ila_0/probe21 [get_nets [list example_checking_inst0/gtwiz_userclk_rx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe22]
set_property port_width 1 [get_debug_ports u_ila_0/probe22]
connect_debug_port u_ila_0/probe22 [get_nets [list example_checking_inst3/gtwiz_userclk_rx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe23]
set_property port_width 1 [get_debug_ports u_ila_0/probe23]
connect_debug_port u_ila_0/probe23 [get_nets [list example_checking_inst1/gtwiz_userclk_rx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe24]
set_property port_width 1 [get_debug_ports u_ila_0/probe24]
connect_debug_port u_ila_0/probe24 [get_nets [list example_checking_inst1/gtwiz_userclk_rx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe25]
set_property port_width 1 [get_debug_ports u_ila_0/probe25]
connect_debug_port u_ila_0/probe25 [get_nets [list example_checking_inst2/gtwiz_userclk_rx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe26]
set_property port_width 1 [get_debug_ports u_ila_0/probe26]
connect_debug_port u_ila_0/probe26 [get_nets [list example_checking_inst0/gtwiz_userclk_rx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe27]
set_property port_width 1 [get_debug_ports u_ila_0/probe27]
connect_debug_port u_ila_0/probe27 [get_nets [list example_checking_inst3/gtwiz_userclk_rx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe28]
set_property port_width 1 [get_debug_ports u_ila_0/probe28]
connect_debug_port u_ila_0/probe28 [get_nets [list example_stimulus_inst3/gtwiz_userclk_tx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe29]
set_property port_width 1 [get_debug_ports u_ila_0/probe29]
connect_debug_port u_ila_0/probe29 [get_nets [list example_stimulus_inst2/gtwiz_userclk_tx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe30]
set_property port_width 1 [get_debug_ports u_ila_0/probe30]
connect_debug_port u_ila_0/probe30 [get_nets [list example_stimulus_inst1/gtwiz_userclk_tx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe31]
set_property port_width 1 [get_debug_ports u_ila_0/probe31]
connect_debug_port u_ila_0/probe31 [get_nets [list example_stimulus_inst0/gtwiz_userclk_tx_active_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe32]
set_property port_width 1 [get_debug_ports u_ila_0/probe32]
connect_debug_port u_ila_0/probe32 [get_nets [list example_stimulus_inst2/gtwiz_userclk_tx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe33]
set_property port_width 1 [get_debug_ports u_ila_0/probe33]
connect_debug_port u_ila_0/probe33 [get_nets [list example_stimulus_inst1/gtwiz_userclk_tx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe34]
set_property port_width 1 [get_debug_ports u_ila_0/probe34]
connect_debug_port u_ila_0/probe34 [get_nets [list example_stimulus_inst0/gtwiz_userclk_tx_usrclk2_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe35]
set_property port_width 1 [get_debug_ports u_ila_0/probe35]
connect_debug_port u_ila_0/probe35 [get_nets [list example_stimulus_inst3/gtwiz_userclk_tx_usrclk2_in]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets hb_gtwiz_reset_clk_freerun_buf_int]
