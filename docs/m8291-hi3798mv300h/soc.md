# M8291 SoC and board

The SoC is a HiSilicon Hi3798MV300H with four Cortex-A53 cores.
Linux uses the Hi3798MV200 description, with changes for the MV300H.

## Chip markings

| Part | Marking |
| --- | --- |
| PCB | `M8291` |
| SoC | `Hi3798 MRBCV30100000H` |
| RAM, two chips | Micron `D9SHD` |
| eMMC | Biwin `BWCMMQ511G08G` |
| Wi-Fi and Bluetooth | Realtek `RTL8822CS` |

## Memory and clocks

| Item | This board | Data sheet of the SoC |
| --- | --- | --- |
| CPU | 600, 900 and 1200 MHz | Clock choices up to 1350 MHz, no rated maximum |
| GPU | 200 MHz at idle | Clock choices from 200 to 675 MHz |
| RAM | 1 GB DDR3-1866, two 16-bit chips | DDR3, DDR3L or DDR4, maximum 32-bit |
| eMMC | 7.47 GB, HS200 at 100 MHz | eMMC 5.0, clock choices up to 200 MHz |

The stock system limits the CPU to 1200 MHz. The CPU voltage is fixed at 1.045 V.

A test at 1350 MHz showed no errors, and the CPU was 13 % faster.
Under full load, the box reached 95 °C after 2 to 3 minutes. Linux then lowered the clock.
The image keeps the 1200 MHz limit, because the box is too hot for a higher clock.
See [cpu-clock.md](cpu-clock.md) to use 1350 MHz.
Full load on all cores for many minutes also lowers the clock at 1200 MHz.

The RAM speed comes from the stock bootloader log.

The kernel reserves 64 MiB for video. Films need more.
See [screen-and-memory.md](screen-and-memory.md).

The CPU slows down at 95 °C. The box stops at 105 °C.
The tests showed 71 to 81 °C with 1080p video, and up to 88 °C with 4K video. They showed up to 95 °C with full CPU load.

```bash
cat /sys/class/thermal/thermal_zone0/temp
```

The output is in 0.001 °C.
This command shows the CPU clock and the temperature:

```bash
sudo armbianmonitor -m
```

## Video limits

These are the limits in the data sheet. The tests on this board used films up to 4K at 30 fps.

| Function | Maximum |
| --- | --- |
| H.265 decoder | 4K at 60 fps, 10-bit |
| H.264 decoder | 4K at 30 fps |
| VP9 decoder | 1080p at 60 fps, 10-bit |
| MPEG-1, MPEG-2, MPEG-4 decoder | 1080p at 60 fps |
| H.264 and H.265 encoder | 1080p at 30 fps |
| HDMI 2.0b output | 4K at 60 fps |

The Linux decoder driver supports 8-bit video only. It does not support VP9.

## Devices

| Device | Connection |
| --- | --- |
| eMMC | `emmc`, 8 bits |
| Wi-Fi | `sd1`, SDIO, 4 bits |
| Bluetooth | `uart2`, H5 protocol |
| Ethernet | `femac`, internal 100 Mbit/s PHY |
| USB | Two USB 2.0 ports |
| HDMI sound | Card 0, device 0 |
| AV jack sound | Card 0, device 1 |

The board has no SD card slot.

## Boot mode and rescue

This section comes from the data sheets. Only the register value is from this board.

1. After reset, the chip starts a program in its internal ROM.
2. If the `USB_BOOT` pin is low, the chip waits for a download from a PC over USB.
   The pin is high by default. This pin information is from the Hi3798MV200 data sheet.
3. If the pin is high, `boot_sel` selects the memory: `001` is NAND flash, `011` is eMMC.

The register `START_MODE` at `0xf8a20000` shows the state.

| Bits | Field | Value |
| --- | --- | --- |
| 24 | `usb_boot` | 0: USB download is on. 1: USB download is off. |
| 11-9 | `boot_sel` | Boot memory |

The value on this board is `0x51400600`: USB download off, start from eMMC.

- The chip cannot start directly from an SD card or a USB stick.
  The fastboot on the eMMC loads Linux from the card.
- Do not erase or write the first 1 MB of the eMMC. The fastboot is there.
- The product brief lists a boot program download over a serial port.
  This is a possible rescue for a damaged fastboot. It needs a PC tool and a fastboot file.
- The chip supports secure boot. The state on this board is not known.
- The position of the `USB_BOOT` pin on this board is not known. Do not short pads to find it.

## eMMC layout

The eMMC has no partition table. The bootloader gives the layout to Linux with `blkdevparts`.

| Area | Offset | Size | Rule |
| --- | --- | --- | --- |
| `fastboot` | 0 | 1 MiB | Never write. The box does not start without it. |
| `bootargs` | 1 MiB | 512 KiB | Bootloader settings. Change only with `saveenv`. |
| `bootargsbak` | 1.5 MiB | 512 KiB | Copy of the settings. `saveenv` did not change it in the test. |
| `recovery` | 2 MiB | 20 MiB | Android. The eMMC installer erases it. |
| `deviceinfo` | 22 MiB | 2 MiB | Keep. It can have data of this box. |
| `securestore`, `baseparam`, `pqparam` | 24 MiB | 3 x 8 MiB | Keep |
| `dtbo`, `logo`, `logobak`, `fastplay`, `recoverybak`, `boot`, `misc` | 48 MiB | 142 MiB | Android. The eMMC installer erases `dtbo`, `recoverybak` and `boot`. |
| `trustedcore` | 190 MiB | 20 MiB | Keep |
| `system`, `cache`, `vendor`, `backup` | 210 MiB | 3696 MiB | Android. Armbian can use it. |
| `private` | 3906 MiB | 50 MiB | Empty on the tested box. Armbian can use it. |
| `userdata` | 3956 MiB | To the end | Android. Armbian can use it. |

The bootloader has code that writes to `deviceinfo`, `baseparam` and `misc`.
Thus Armbian uses only the space from 210 MiB to the end.

An installation of Armbian on the eMMC must keep `fastboot` and the areas with the rule "Keep".
It must not write a partition table, because the table is inside `fastboot`.
Use `m8291-emmc-install`, see [install.md](install.md#install-on-the-emmc).

## Data sheets

| Document | Date |
| --- | --- |
| Hi3798M V300 Brief Data Sheet, 00B01 | 2017-07-04 |
| Hi3798M V300/V300H Data Sheet, 00B02 | 2018-04-30 |

## Pins

| Signal | Pin | Polarity |
| --- | --- | --- |
| Red LED, eMMC activity | `GPIO5_0` | Active high |
| Green LED, power | `GPIO5_2` | Active high |
| Bluetooth enable | `GPIO4_2` | Active high |
| Wi-Fi reset, not verified | `GPIO4_3` | Active low |

## Serial port

The debug UART is `uart0`. Linux uses the name `ttyAMA0`.
The speed is 115200 baud.
