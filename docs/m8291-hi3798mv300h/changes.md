# M8291 source changes

The board id is `m8291-hi3798mv300h`.
The family is `histb`.
The kernel branches are `edge`, kernel 7.4, and `current`, kernel 7.3.

## Files

| File | Role |
| --- | --- |
| `config/boards/m8291-hi3798mv300h.tvb` | Board entry, firmware files |
| `config/bootscripts/boot-m8291-hi3798mv300h.cmd` | Start script |
| `config/sources/families/histb.conf` | Family entry |
| `config/kernel/linux-histb-{current,edge}.config` | Kernel configuration |
| `extensions/histb-boot.sh` | Builds the boot programs |
| `packages/bsp/m8291-hi3798mv300h/` | eMMC tools |
| `lib/functions/image/initrd.sh` | The build makes a new initrd if a udev rule changes |
| `patch/kernel/archive/histb-7.4/` | Kernel patches for `edge` |
| `patch/kernel/archive/histb-7.3/` | Kernel patches for `current` |
| `patch/kernel/archive/histb-7.4/dt/hi3798mv300h-m8291.dts` | Board device tree |

## Kernel patches

| Patches | Source |
| --- | --- |
| `000` to `815` | <https://github.com/histb-mainline/patches> |
| `850` to `874` | Changes for the Hi3798MV300H and driver fixes |
| `852` | Based on <https://github.com/hataketsu/hi3798mv300-mainline> |

`histb-7.3` has the same patches, with these differences:

- `003` adds a memory helper from kernel 7.4.
- `260-01` and `807-01` are not included. This box does not need them.

Make a change to a board patch or to the device tree in both folders.

## Boot programs

The stock bootloader is 32-bit.
It starts `stage1.bin`. `stage1.bin` starts the TF-A program `bl31.bin`.
`bl31.bin` starts the 64-bit kernel.
Both programs run from RAM. The image does not change the bootloader.

## Firmware

The image has only the firmware for this board and for common USB adapters.
The file `/etc/dpkg/dpkg.cfg.d/m8291-firmware` lists the firmware to keep.
To get all firmware, delete that file and install `armbian-firmware` again.

The build downloads the Bluetooth firmware from the `linux-firmware` release 20261224.
The build stops if a checksum is wrong.

## eMMC lock

A udev rule makes the eMMC read-only in Linux.
The rule does nothing if the system runs from the eMMC.
It protects the stock bootloader, see [install.md](install.md#emmc-write-protection).

## eMMC installer

The tools are in `packages/bsp/m8291-hi3798mv300h`. The build copies them to `/usr/local/sbin`.
The installer in Armbian erases the stock bootloader. These tools keep it.
The build blocks the installer in Armbian with `block-armbian-install.sh`.

## eMMC areas

The kernel has `CONFIG_CMDLINE_PARTITION`.
It can read the eMMC areas from `blkdevparts` in the kernel command line.
The start script on the card does not use `blkdevparts`. An installation on the eMMC uses it.

## Board settings

| Setting | Value | Result |
| --- | --- | --- |
| `BOOTFS_TYPE` | `fat` | The stock bootloader reads only FAT |
| `video=` in `boot.cmd` | `HDMI-A-1:1920x1080` | 4K screens start with 1080p, see [screen-and-memory.md](screen-and-memory.md) |
| `CONFIG_CMA_SIZE_MBYTES` | `64` | Memory for video. Films need more, see [screen-and-memory.md](screen-and-memory.md) |
| `BOOTSIZE` | `256` | `/boot` is 256 MiB |
| `KERNEL_BTF` | `no` | BPF tools that need BTF do not work |
| `CPUMAX` | `1200000` | The family file sets the CPU limit, see [cpu-clock.md](cpu-clock.md) |
| `EXTRAWIFI` | `no` | No Wi-Fi drivers from outside the kernel |
| `BSPFREEZE` | `yes` | `apt upgrade` does not replace the board packages |
| `PACKAGE_LIST_RM` | `armbian-firstrun-gui` | No first-run wizard |
