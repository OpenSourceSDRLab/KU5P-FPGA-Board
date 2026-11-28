# Power microcontroller firmware

Firmware of the on-board power-sequencing microcontroller (XM1008K6U6, compatible with STM32F031; select STM32F031K4 as the device). It enables the FPGA supply rails in order, sets VCCINT on the MPQ8645 regulator (0.85 V or 0.87 V according to the POWR-MD switch), drives the STATE LEDs and the fan, and handles the POWER button.

| Folder | Contents |
|---|---|
| `driver/` | GPIO, ADC, I2C and MPQ8645 drivers |
| `user/` | main program, interrupt handlers and configuration headers |
| `Project/` | Keil MDK project file |

To build it, add the STM32F0 Standard Peripheral Library and CMSIS from STMicroelectronics, and the Keil RTX kernel from Arm Keil MDK (not included, see [NOTICE.md](../../NOTICE.md)). The ready-made firmware image is not published; request it from support@opensourcesdrlab.com.
