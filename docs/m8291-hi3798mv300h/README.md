# M8291 Hi3798MV300H

This directory records the facts and the Armbian changes for the TV box with PCB `M8291`.

| Page | Content |
| --- | --- |
| [soc.md](soc.md) | Hardware |
| [changes.md](changes.md) | Source changes |
| [install.md](install.md) | Build, install, upgrade and backup |
| [cpu-clock.md](cpu-clock.md) | Higher CPU clock |
| [ir-remote.md](ir-remote.md) | Remote control keys |
| [test-video-audio.md](test-video-audio.md) | Tests for video and sound, with the packages |
| [video-playback.md](video-playback.md) | Video on HDMI |
| [screen-and-memory.md](screen-and-memory.md) | Screen mode and video memory |
| [video-convert.md](video-convert.md) | Video conversion in hardware |
| [av-video.md](av-video.md) | Developer note for video on the AV jack |

## Hardware

| Part | Value |
| --- | --- |
| SoC | HiSilicon Hi3798MV300H |
| CPU | 4x Cortex-A53, 64-bit, 1.2 GHz, optional 1.35 GHz |
| GPU | Mali-450 |
| RAM | 1 GB DDR3-1866, 32-bit |
| Storage | 8 GB eMMC, 7.47 GB usable, HS200 at 100 MHz |
| Wi-Fi | RTL8822CS, 2.4 and 5 GHz, 802.11ac, 2 antennas |
| Bluetooth | RTL8822CS |
| Ethernet | 100 Mbit/s |
| USB | Two USB 2.0 ports |
| Video and sound outputs | HDMI, AV jack |
| Other | IR receiver, two LEDs, no SD card slot |

See [soc.md](soc.md) for the limits in the data sheets.

## MAC address

| Action                           | Ethernet   | Wi-Fi      |
| -------------------------------- | ---------- | ---------- |
| Kernel upgrade                   | No change  | No change  |
| Move from card to eMMC           | No change  | No change  |
| New installation of this image   | Changes    | No change  |
| Change to or from a different OS | Can change | Can change |

The board has no Ethernet MAC address that Linux can read.
`systemd` calculates the address from `/etc/machine-id`.
Each new installation has a new `/etc/machine-id`.
The Wi-Fi driver reads the MAC address from the Wi-Fi chip.
If the chip has no address, the driver makes a random address at each start.
The kernel log shows a random Ethernet address at each start. `systemd` replaces that address.
These facts come from the source code and one boot log.

Check the addresses on the box.

```bash
ip -br link
sudo dmesg | grep -iE 'mac address|efuse mac'
```

## Names

This board can have different names.
Shops, operators and firmware sites can use a name that is not in this table.

| Source | Name |
| --- | --- |
| PCB print | `M8291` |
| SoC | `Hi3798MV300H` |
| China Mobile model, from firmware sites | `CM201-2` |
| Stock Android `ro.product.vendor.model` | `Hi3798MV300H` |
| Stock Android `ro.product.board` | `bigfish` |
| Armbian board id | `m8291-hi3798mv300h` |
| Kernel device tree | `hi3798mv300h-m8291.dtb` |

The name on the case is not sufficient.
Boxes with the name CM201-2 can have a different board inside.
Open the box and check these three items before you use this image:

1. The PCB print is `M8291`.
2. The second line on the SoC has `V30` and ends with `H`.
3. The Wi-Fi chip is `RTL8822CS`.

![Board top](photos/board-top.jpg)

## Status

The tests used the `edge` image with kernel 7.4 on one box.

| Function | Status |
| --- | --- |
| Start from a USB card reader | Works, with commands on the serial port |
| Automatic start from the card | Works after one change of `bootcmd`, see [install.md](install.md) |
| Installation on the eMMC | Works, and the box starts without the card. See [install.md](install.md#install-on-the-emmc) |
| USB | Works. A keyboard can be connected at any time. |
| Ethernet | Works, 100 Mbit/s full duplex |
| Wi-Fi | Works |
| Bluetooth | The radio works. No device is paired yet. The stock remote does not pair. |
| HDMI video | Works at 1080p, 30 Hz and 60 Hz. 4K at 30 Hz works. 4K at 60 Hz does not work. See [screen-and-memory.md](screen-and-memory.md). |
| HDMI sound | Works |
| AV jack | Sound works. Video is not tested, and the display driver does not support it yet. See [av-video.md](av-video.md). |
| Video decoder | Works for H.264, H.265 and MPEG-2. 4K at 30 fps works. |
| Video encoder and scaler | Work, see [video-convert.md](video-convert.md) |
| IR receiver | Works |
| LEDs | Work |
| Temperature sensor | Works |

## Photos

| Photo | Content |
| --- | --- |
| [board-top.jpg](photos/board-top.jpg) | Top side |
| [board-bottom.jpg](photos/board-bottom.jpg) | Bottom side, serial number removed |
| [soc-emmc.jpg](photos/soc-emmc.jpg) | SoC and eMMC |
| [ram-j14.jpg](photos/ram-j14.jpg) | RAM and header `J14` |
| [wifi-rtl8822cs.jpg](photos/wifi-rtl8822cs.jpg) | Wi-Fi and Bluetooth chip |
