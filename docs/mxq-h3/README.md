# MXQ H3 Q44

This directory records the H3 TV box facts and the Armbian changes.

Read [soc.md](soc.md) for the hardware.
Read [changes.md](changes.md) for the source changes.
Read [install.md](install.md) for install and update steps.

The stock Android image and the PCB photos supply the hardware facts.
The pin layout is the same as the Sunvell R69 in upstream Armbian.
The board packages use the official Armbian package names.
The image freezes them with `apt-mark hold`, see [install.md](install.md).

## Names

| Source                          | Name                  |
| ------------------------------- | --------------------- |
| Stock Android `ro.product.model` | `Ausha MXQ`          |
| PCB silkscreen                  | `Q44_V4.1_20210120`   |
| Allwinner reference design      | `dolphin-fvd-p1`      |
| Armbian board id                | `mxq-h3`              |
| Armbian board name              | `MXQ H3 Q44`          |
| Kernel device tree              | `sun8i-h3-mxq.dtb`    |

Many boxes use the name MXQ.
These boxes use different SoCs.
Use the PCB name `Q44` to identify this board.

## Overview

| Part                    | Value                                      |
| ----------------------- | ------------------------------------------ |
| SoC                     | Allwinner H3                               |
| CPU                     | 4x Cortex-A7, 32-bit, 480 MHz to 1.008 GHz |
| GPU                     | Mali-400 MP2                               |
| RAM                     | 1 GiB DDR3L, 624 MHz                       |
| Storage                 | 8 GB eMMC, 7.28 GiB usable, 8 bits, DDR52  |
| SD card                 | One slot, 4 bits                           |
| Ethernet                | 100 Mbit/s, internal PHY                   |
| Wi-Fi                   | iComm SV6256P, 2.4 and 5 GHz, SDIO         |
| PMIC                    | None                                       |
| Video and sound outputs | HDMI, AV jack                              |
| Other                   | USB host, IR receiver, two LEDs            |
| Kernel                  | `current` 6.18, `edge` 7.3                 |

See [soc.md](soc.md) for the details.

## MAC address

| Action                           | Ethernet   | Wi-Fi      |
| -------------------------------- | ---------- | ---------- |
| Kernel upgrade                   | No change  | No change  |
| Move from SD card to eMMC        | No change  | No change  |
| New installation of this image   | No change  | No change  |
| Change to or from a different OS | Can change | Can change |

U-Boot calculates the Ethernet MAC address from the SoC ID.
The address starts with `02:`.
The Wi-Fi driver reads the MAC address from the Wi-Fi chip.
If the chip has no address, the driver uses `00:33:33:33:33:33`.
Two boxes with that address cannot use the same network.
These facts come from the source code. No test on the board is recorded.

Check the addresses on the box.

```bash
ip -br link
sudo dmesg | grep -iE 'mac address|efuse mac'
```

## Status

The board test used the edge image of release `h3_mxq_2026-11-03`.
The image was installed to the eMMC with `armbian-config`.

| Function               | Status                                                |
| ---------------------- | ----------------------------------------------------- |
| Image build, current   | Builds, kernel 6.18.60                                |
| Image build, edge      | Builds, kernel 7.3.1                                  |
| Cold boot, SD and eMMC | Works                                                 |
| Warm reboot, eMMC      | Works                                                 |
| CPU and RAM stress     | 10 min at 1008 MHz, 0 errors, 73.6 °C peak, no throttling |
| Ethernet               | 100 Mbit/s full duplex                                |
| Wi-Fi                  | 5 GHz, WPA, DHCP. 0% ping loss. 14 to 89 Mbit/s download. |
| HDMI video             | Works                                                 |
| Audio                  | Codec and HDMI devices register. Playback not tested. |
| IR receiver            | Registers as `rc0`. Remote not tested.                |
| LEDs, USB, SD, eMMC    | Work. eMMC runs DDR52, 8 bits.                        |
| Kernel 6.18 on the board | Not tested                                          |

The CPU runs at 1008 MHz at most.
The stock firmware uses the same limit at a fixed 1.30 V.
U-Boot v2026.07 does not boot this board, see [changes.md](changes.md).

## Photos

The debug header is `RX TX GND`, next to the RAM.
The SoC is under the heat sink.

| Photo                                                    | Content                                          |
| -------------------------------------------------------- | ------------------------------------------------ |
| [pcb-label-ram.jpg](photos/pcb-label-ram.jpg)            | PCB name, debug header, RAM, and heat sink       |
| [ram-serial-pads.jpg](photos/ram-serial-pads.jpg)        | Both RAM chips and the debug header              |
| [emmc-wifi-ethernet.jpg](photos/emmc-wifi-ethernet.jpg)  | eMMC, Wi-Fi chip, and Ethernet magnetics         |
| [emmc-kioxia.jpg](photos/emmc-kioxia.jpg)                | Kioxia `THGBMHG6C1LBAIL` eMMC marking            |
| [wifi-sv6256p.jpg](photos/wifi-sv6256p.jpg)              | iComm `SV6256P` Wi-Fi chip marking               |

![PCB label and RAM](photos/pcb-label-ram.jpg)
