---
title: KU5P-FPGA-Board Quick Start Guide
product: KU5P-FPGA-Board
doc_id: OSSDRLAB-KU5P-FPGA-Board-QSG
version: 1.0
date: 2026-11-28
repo: https://github.com/OpenSourceSDRLab/KU5P-FPGA-Board
---

<!-- ossl:header -->
<p><a href="https://www.opensourcesdrlab.com"><img src="../images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# KU5P-FPGA-Board Quick Start Guide

| Product | Document | Version | Date |
|---|---|---|---|
| KU5P-FPGA-Board | OSSDRLAB-KU5P-FPGA-Board-QSG | 1.0 | 2026-11-28 |
<!-- /ossl:header -->

## 1. Overview

The OpenSourceSDRLab KU5P FPGA Development Board is built around the Xilinx Kintex UltraScale+ XCKU5P-FFVB676. It provides 2 GB of 32-bit DDR4, PCIe 3.0 x4, a QSFP28 optical port, an FMC HPC connector, Gigabit Ethernet, HDMI output, a TF card socket, an OLED display and on-board JTAG and UART.

<p align="center"><img src="../images/KU5P-FPGA-Board-main.jpg" alt="KU5P FPGA Development Board" width="45%"></p>

This guide covers power, first power-on, JTAG and flash programming, the example designs and the PCIe test.

## 2. What you need

| Item | Notes |
|---|---|
| KU5P FPGA Development Board | |
| Power adapter | 9 V USB Type-C adapter supplied with the board; DC-IN also accepts 12 V. Never exceed 12 V |
| USB Type-C data cable | for the DEBUG port (JTAG and serial console) |
| Windows PC with Vivado 2020.1 | download from AMD: <https://www.xilinx.com/support/download.html>; Vivado 2018.3 with SDK for the MicroBlaze examples |
| Release files | `KU5P-FPGA-Board_prebuilt_Vivado2020.1.zip` from the [Releases](../../../releases) page |
| Optional | QSFP28 module and fibre, HDMI display, two OV5640 camera modules, TF card, PC with a free PCIe slot |
| Serial terminal | any serial terminal program |

> **Note:** install Vivado and keep your projects in paths without spaces or non-English characters, and keep the paths short.

## 3. Board connectors and controls

| Item | Function |
|---|---|
| **DC-IN** (upper USB Type-C) | power input only |
| **DEBUG** (lower USB Type-C) | JTAG and UART through the FT2232H; it does not power the board |
| PCIe edge connector | PCIe 3.0 x4 in an x8 mechanical edge; also powers the board (12 V) |
| QSFP28 | 4-lane optical port |
| FMC HPC | 34 LA differential pairs (VADJ 1.8 V) and 8 GTY lanes |
| G-ETH | Gigabit Ethernet |
| HDMI | video output |
| TF socket | microSD card (SDIO or SPI) |
| 40-pin header | 34 I/O at 3.3 V, plus 5 V and 3.3 V |
| POWER button | power on and off, reconfigure |
| POWR-MD switch (2 positions) | see section 4 |
| STATE LEDs | orange: power is present; blue: the FPGA core supply (VCCINT) is good |
| LED1–LED6, KEY1, KEY2 | user LEDs and keys |
| FAN | heatsink fan |

The schematics are in `hardware/` and the dimension drawing in `hardware/mechanical/`.

## 4. Power on and off

**Power switch settings** (POWR-MD; the other side of each position is marked with its number):

| Position | ON | OFF |
|---|---|---|
| 1 | VCCINT 0.85 V (default use) | VCCINT 0.87 V, for large high-frequency designs; power-cycle after changing |
| 2 | power on automatically when power is applied | hold the POWER button to power on |

- **From DC-IN:** plug in the adapter, then hold **POWER** for 2–3 seconds (not needed if position 2 is ON). The fan starts.
- **From a PCIe slot:** the board powers on automatically with the PC.
- A short press of **POWER** reloads the FPGA from flash (a bitstream loaded over JTAG is lost).
- **Power off:** with position 2 OFF, hold POWER for 2–3 seconds. With position 2 ON, remove power. In a PCIe slot, shut down the PC.

If DC-IN and PCIe power are both connected, the higher voltage supplies the board; both inputs have reverse-current protection. A 5 V USB charger on DC-IN is usually enough for temporary use. Keep the heatsink and fan fitted, especially for DDR4 and PCIe designs.

## 5. First test

1. Power the board. The factory flash image runs a running-LED pattern.
2. Connect **DEBUG** to the PC. The debugger normally works with the drivers installed by Vivado; disconnect the cable while installing them.
3. Open Vivado Hardware Manager, **Open Target**, **Auto Connect**. Allow any firewall prompt, otherwise the local hardware server cannot be reached.
4. Program a `.bit` file from the release package, for example `00led_stream`. Load the matching `.ltx` file when there is one.

> **Tip:** connect only one Xilinx download cable to the PC at a time. If the connection drops, try a shielded USB cable.

## 6. Program the configuration flash

The board boots from QSPI flash (master SPI mode).

1. Build or take an `.mcs` file. In Vivado: **Tools > Generate Memory Configuration File**, format MCS, interface SPIx4.
2. In Hardware Manager, right-click the FPGA, **Add Configuration Memory Device**, and select the MT25QU256 device.
3. Program the `.mcs` file, then power-cycle the board or press **POWER** briefly.

`led_stream.mcs` in the release package restores the factory LED pattern.

## 7. Constraints, clocks and common pins

| Signal | FPGA pins | Standard |
|---|---|---|
| 50 MHz clock | E18 | LVCMOS18 |
| 100 MHz differential clock | T24 (P) | LVDS |
| 156.25 MHz GTY reference clock | V7 | transceiver reference |
| UART TXD / RXD | AA13 / Y13 | LVCMOS33 |
| LED1–LED6 | K10, K9, J11, J10, J9, H9 | LVCMOS33 |
| KEY1 / KEY2 | AF14 / AF15 | LVCMOS33 |
| EEPROM SDA / SCL | AD14 / AC13 | LVCMOS33 |
| TF CLK, CMD, DATA0–3 | E11, E10, F10, G10, G9, F9 | LVCMOS33 |
| OLED D0, D1, DC, RST | AA14, AA15, AB14, W16 | LVCMOS33 |

In SPI mode the TF card uses CLK = SCLK, DATA3 = CS, DATA0 = MISO and CMD = MOSI. Complete pin sets are in `hardware/constraints/`; the 40-pin header pins are printed on the board.

**FMC:** the board uses the ASP-134486-01 connector; the mezzanine card needs ASP-134488-01. The LA banks (66, 67) are HP banks powered by VADJ, 1.8 V by default. VADJ can be changed to 1.5 V or 1.2 V by replacing resistor RA1 (R28 = 200 kΩ; RA1 = 200 kΩ gives 1.2 V, 133 kΩ gives 1.5 V, 100 kΩ gives 1.8 V).

> **Warning:** never set VADJ above 1.8 V; it can permanently damage the FPGA. Check the heatsink clearance before fitting a tall mezzanine card.

## 8. Example designs

The designs are in `examples/`; see `examples/README.md` for the list. Open the `.xpr` file in Vivado, let it regenerate the IP outputs, then run synthesis, implementation and bitstream generation.

- **Ethernet (32):** the design answers ARP and echoes UDP. Board IP `192.168.1.10`, MAC `12:34:56:78:90:AB`; set the PC to the same subnet.
- **Cameras (15–19):** wire the OV5640 modules to the 40-pin header as shown in `examples/15_ov5640_config/OV5640-wiring.jpg`.
- **Transceivers (25–27):** fit a QSFP28 module or loopback before testing.

## 9. PCIe (XDMA) test

1. Build `28pcie_xdma_ddr4` or `29pcie_xdma_bram` (or take its bitstream), and write it to the configuration flash (section 6).
2. Power off the PC, plug the board into a PCIe slot and start the PC.
3. Install the XDMA driver published by AMD (Answer Record 65444): <https://support.xilinx.com/s/article/65444>. Restart if the device is not listed.
4. Read and write with the AMD driver sample programs, or build `software/pcie-tools/` with Qt 6 and MSVC (Release build), click **Open XDMA**, then run the read and write tests.

## 10. Power microcontroller firmware

The power-sequencing microcontroller (XM1008K6U6, compatible with STM32F031) is already programmed. Reflash it only if the board no longer powers up correctly: request the firmware image from support@opensourcesdrlab.com, connect a J-Link to the four SWD pads, select device **STM32F031K4**, load the image with J-Flash and program it while the board is powered.

## 11. Support

- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>
- Blog and user manuals: <https://blog.opensourcesdrlab.com>

<!-- ossl:footer -->
---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
<!-- /ossl:footer -->
