# MXQ Pro S905L

This directory records the S905L TV box facts and the Armbian changes.

Read [soc.md](soc.md) for the hardware.
Read [changes.md](changes.md) for the source changes.
Read [install.md](install.md) for install and update steps.
Read [ir-remote.md](ir-remote.md) to map the remote control keys.

The stock eMMC backup, the boot logs and the PCB photos supply the hardware facts.
The board packages use the official Armbian package names.
The image freezes them with `apt-mark hold`, see [install.md](install.md).

## Names

| Source                          | Name                          |
| ------------------------------- | ----------------------------- |
| Stock Android `ro.product.model` | `TVBOX`                      |
| Stock Android `ro.product.board` | `p201`                       |
| Armbian board id                | `mxqpro-s905l`                |
| Armbian board name              | `MXQ Pro S905L`               |
| Kernel device tree              | `meson-gxl-s905l-mxqpro.dtb`  |

Many boxes use the name MXQ Pro.
These boxes use different SoCs.
Check that the SoC is an S905L before you use this image.

## Status

No test of this build on the board is complete.
The P212 column shows a July 2025 test on this box.
That test used the Armbian `aml-s9xx-box` image with kernel 6.12.40 and the P212 device tree.

| Function                   | This build                     | P212 test                       |
| -------------------------- | ------------------------------ | ------------------------------- |
| U-Boot package             | Builds                         | -                               |
| Device tree                | Compiles for 6.18, 7.3 and 7.4 | -                               |
| Full image                 | Not built                      | -                               |
| Ethernet                   | Not tested                     | 100 Mbit/s full duplex          |
| eMMC                       | Not tested                     | DDR mode. HS200 fails.          |
| HDMI                       | Not tested                     | The display driver starts       |
| Audio                      | Not tested                     | The drivers load                |
| IR receiver                | Not tested                     | The driver loads                |
| LEDs, button               | Not tested                     | Not in the P212 tree            |
| SD card                    | Not tested                     | Not tested                      |
| Wi-Fi                      | `SV6051P`, no driver           | The SDIO card is found, no driver |
| Bluetooth                  | The board has no Bluetooth chip | The Broadcom probe times out   |

## Photos

| Photo                                                         | Content                                         |
| ------------------------------------------------------------- | ----------------------------------------------- |
| [board-top.jpg](photos/board-top.jpg)                         | Top side                                        |
| [soc-ram.jpg](photos/soc-ram.jpg)                             | `S905L` SoC and the Biwin RAM                   |
| [emmc-kingston.jpg](photos/emmc-kingston.jpg)                 | Kingston `EMMC08G-M728` eMMC                    |
| [wifi-sv6051p.jpg](photos/wifi-sv6051p.jpg)                   | `SV6051P` Wi-Fi chip and its 24 MHz crystal     |
| [serial-headers.jpg](photos/serial-headers.jpg)               | Serial headers `J300` and `2J1`                 |
| [ports-ethernet-audio.jpg](photos/ports-ethernet-audio.jpg)   | Ports, Ethernet magnetics and audio amplifier   |
| [led-ir-pcb-name.jpg](photos/led-ir-pcb-name.jpg)             | PCB name, LED and IR receiver                   |

![Board top](photos/board-top.jpg)
