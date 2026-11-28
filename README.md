<p><a href="https://www.opensourcesdrlab.com"><img src="images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# KU5P-FPGA-Board

Schematics, pin constraints, Vivado example designs and prebuilt files for the **OpenSourceSDRLab KU5P FPGA Development Board**, a Xilinx Kintex UltraScale+ XCKU5P board with PCIe 3.0 x4, a QSFP28 optical port and an FMC HPC connector.

<p align="center">
  <img src="images/KU5P-FPGA-Board-main.jpg" alt="KU5P FPGA Development Board" width="45%">
  <img src="images/KU5P-FPGA-Board-angle-1.jpg" alt="KU5P FPGA Development Board, angled view" width="45%">
</p>

## Product link

<https://opensourcesdrlab.com/products/opensourcesdrlab-fpga-development-board-fpga-xilinx-ku5p-kintex-ultra-scale-xilinx>

## About the board

- FPGA: Xilinx Kintex UltraScale+ **XCKU5P-FFVB676** (the projects target `xcku5p-ffvb676-2-i`)
- Memory: 2 GB, 32-bit DDR4; QSPI configuration flash; 24C02 EEPROM; microSD (TF) card socket
- High speed: **PCIe 3.0 x4** edge connector, **QSFP28** (4 lanes), **FMC HPC** (34 LA pairs and 8 GTY lanes, VADJ 1.8 V by default)
- Network and video: Gigabit Ethernet (RTL8211E), HDMI output
- Debug: on-board JTAG and UART (FT2232H) on a USB Type-C port
- Other: 0.96-inch OLED (SSD1306), 40-pin 2.54 mm header (34 I/O, 3.3 V), 6 user LEDs, 2 user keys, 50 MHz, 100 MHz and 156.25 MHz clocks
- Power: USB Type-C DC-IN (9 V adapter, 12 V maximum) or the PCIe slot; a small microcontroller sequences the rails
- Tools: Vivado / Vitis **2020.1** (the MicroBlaze examples were made with Vivado / SDK 2018.3)

## Quick start

1. Connect the supplied power adapter to the **DC-IN** port and hold the **POWER** button for about 2 seconds. The factory flash image runs an LED chaser.
2. Connect the **DEBUG** port to your PC for JTAG and the serial console.
3. Open an example from `examples/` in Vivado, or program a bitstream from the [Releases](../../releases) page.

The full steps are in the **[Quick Start Guide](docs/Quick-Start-Guide.md)** ([PDF](docs/Quick-Start-Guide.pdf)).

## Repository layout

| Path | Contents |
|---|---|
| `hardware/` | Schematics (Rev D and Rev C), pin constraint files (`.xdc`), expansion header trace lengths, dimension and acrylic cover drawings (PDF) |
| `examples/` | 38 example designs and code folders: Vivado projects, HLS sources and MicroBlaze applications ([list](examples/README.md)) |
| `firmware/power-mcu/` | Source of the power-sequencing microcontroller firmware |
| `software/pcie-tools/` | Qt source of the Windows PCIe (XDMA) read/write speed test tool |
| `docs/` | Quick Start Guide (Markdown and PDF) |
| `images/` | Product photos |

## Downloads (Releases)

Large files are attached to the [Releases](../../releases) page instead of being stored in the repository:

| File | Contents |
|---|---|
| `KU5P-FPGA-Board_prebuilt_Vivado2020.1.zip` | Prebuilt bitstreams (`.bit`), debug probes (`.ltx`), the factory LED flash image (`.mcs`) and two MicroBlaze `.elf` files, one folder per example |
| `SHA256SUMS.txt` | SHA-256 checksums of the files above |

The power microcontroller firmware image is not published; request it from support@opensourcesdrlab.com.

Check a download with `shasum -a 256 -c SHA256SUMS.txt` (macOS / Linux) or `certutil -hashfile <file> SHA256` (Windows).

## Licence

Files created by OpenSourceSDRLab are released under the [Apache License 2.0](LICENSE). Parts of the examples come from Xilinx/AMD, STMicroelectronics and others and remain under their own licences; see [NOTICE.md](NOTICE.md).

## Support

- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>
- Blog and user manuals: <https://blog.opensourcesdrlab.com>

---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
