# IK316 eMCP

This directory records the H616 board facts and the Armbian changes.

Read [soc.md](soc.md) for the hardware.
Read [changes.md](changes.md) for the source changes.
Read [install.md](install.md) for install and update steps.

The stock Android device tree and boot0 supply the pin and DRAM facts.
The running board confirms the SoC, the memory size, Ethernet, Wi-Fi, and the eMMC boot.
The board packages use the official Armbian package names.
The image freezes them with `apt-mark hold`, see [install.md](install.md).

## Overview

| Part         | Value                                              |
| ------------ | -------------------------------------------------- |
| SoC          | Allwinner H616, marking `IK316-H`                  |
| CPU          | 4x Cortex-A53, 64-bit, 480 MHz to 1.512 GHz        |
| GPU          | Mali-G31                                           |
| RAM          | 1 GiB LPDDR3, 720 MHz                              |
| Storage      | 8 GB eMMC, 7.3 GiB usable, 8 bits, DDR52 at 50 MHz |
| SD card      | One slot, 4 bits                                   |
| Ethernet     | 100 Mbit/s, internal AC300 PHY                     |
| Wi-Fi        | iComm SV6256P, SDIO                                |
| PMIC         | AXP313A                                            |
| Video output | HDMI                                               |
| Other        | USB host, IR receiver, FD655 display, four LEDs    |
| Kernel       | `current` 6.18, `edge` 7.3                         |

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

## Photos

The PCB silkscreen is `IK316Q-EMCP_V4.1 221024`.
The debug header is `RX TX GND`, next to the SoC.

| Photo                                                  | Content                                           |
| ------------------------------------------------------ | ------------------------------------------------- |
| [board-top.jpg](photos/board-top.jpg)                  | Top side                                          |
| [soc-serial-header.jpg](photos/soc-serial-header.jpg)  | SoC, eMCP, 24 MHz crystal, and the debug header   |
| [soc-ik316h-emcp.jpg](photos/soc-ik316h-emcp.jpg)      | `IK316-H` SoC marking and the eMCP                |
| [wifi-sv6256p.jpg](photos/wifi-sv6256p.jpg)            | iComm SV6256P Wi-Fi chip and the Ethernet magnetics |
| [pmic-wifi-ethernet.jpg](photos/pmic-wifi-ethernet.jpg) | PMIC area, SoC heat sink, Wi-Fi, and Ethernet     |

![Board top](photos/board-top.jpg)
