# MXQ Pro S905L

This directory records the S905L TV box facts and the Armbian changes.

Read [soc.md](soc.md) for the hardware.
Read [changes.md](changes.md) for the source changes.
Read [install.md](install.md) for install and update steps.
Read [ir-remote.md](ir-remote.md) to map the remote control keys.

The stock eMMC backup and the boot logs supply the hardware facts.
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
| Wi-Fi                      | The chip is not identified     | The SDIO card is found, no driver |
| Bluetooth                  | Off                            | The Broadcom probe times out    |
