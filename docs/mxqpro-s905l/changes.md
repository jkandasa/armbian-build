# MXQ Pro S905L source changes

The board id is `mxqpro-s905l`.
The family is `meson-gxl`.
Kernel targets are `oldlts`, `current` and `edge`.

## Files

| File                                                               | Role                                  |
| ------------------------------------------------------------------ | ------------------------------------- |
| `config/boards/mxqpro-s905l.tvb`                                   | Board entry, boot files, LED rule     |
| `config/kernel/linux-mxqpro-s905l-oldlts.config`                   | Kernel 6.18 configuration             |
| `config/kernel/linux-mxqpro-s905l-current.config`                  | Kernel 7.3 configuration              |
| `config/kernel/linux-mxqpro-s905l-edge.config`                     | Kernel 7.4 configuration              |
| `extensions/ssv6051.sh`                                            | Builds the Wi-Fi driver               |
| `packages/blobs/amlogic/mxqpro/bootloader.img`                     | Stock bootloader, BL2 and FIP         |
| `packages/blobs/amlogic/mxqpro/s905_autoscript.cmd`                | Starts `u-boot.ext` from SD or USB    |
| `packages/blobs/amlogic/mxqpro/emmc_autoscript.cmd`                | Starts `u-boot.ext` from the eMMC     |
| `packages/blobs/amlogic/mxqpro/aml_autoscript.cmd`                 | Sets the stock U-Boot to look for SD, USB and eMMC |
| `patch/u-boot/v2026.01/board_mxqpro-s905l/add-board-mxqpro.patch`  | U-Boot defconfig and board tree       |
| `patch/kernel/archive/meson64-6.18/dt/meson-gxl-s905l-mxqpro.dts`  | Kernel 6.18 board tree                |
| `patch/kernel/archive/meson64-7.3/dt/meson-gxl-s905l-mxqpro.dts`   | Kernel 7.3 board tree                 |
| `patch/kernel/archive/meson64-7.4/dt/meson-gxl-s905l-mxqpro.dts`   | Kernel 7.4 board tree                 |

The three kernel trees are identical.
Keep all copies identical.

## U-Boot

The board uses mainline U-Boot v2026.01.
The build keeps the stock BL2, BL30, BL301 and BL31.
The stock BL2 starts the LPDDR3.
The `gxlimg` tool replaces only BL33.

`bootloader.img` is the stock eMMC from byte 512 to byte `0xaf000`.
Change `UBOOT_HASH_EXTRA` in the board file when this file changes.

The package has two U-Boot files.

| File         | Content                  | Use                              |
| ------------ | ------------------------ | -------------------------------- |
| `u-boot.bin` | Full bootloader          | Written to the disk at sector 1  |
| `u-boot.ext` | Mainline U-Boot only     | Started by the stock U-Boot      |

The stock U-Boot reads only FAT.
The image has a FAT `/boot` partition for that reason.

## Kernel tree

The tree includes `meson-gxl-s905x-p212.dts`.
That file supplies HDMI, AV, audio, CEC, the IR receiver, Ethernet and USB.
The tree changes these parts:

- 1 GiB memory
- eMMC at 50 MHz DDR, no HS200
- the power LED, the network LED and the button
- `uart_A` off, because the board has no Bluetooth chip

The tree has no remote key map.
Set the keys on the board, see [ir-remote.md](ir-remote.md).

## Wi-Fi driver

The extension applies the `ssv6051` driver patch of the `rockchip` kernels.
Each kernel version uses the patch for the same version.
The firmware comes from the `armbian-firmware` package.
That firmware is not the same file as the stock firmware.
The firmware settings use a 24 MHz crystal, the same as the board.
The SDIO ID loads the module at boot.

## Small image

The board has its own kernel configuration.
The shared `meson64` configuration sets about 4200 modules.
The board configuration sets about 1000 modules.

The configuration keeps these drivers:

- all drivers for the devices in the board tree
- USB storage, network, Wi-Fi, Bluetooth, serial, audio and webcam devices
- the common network, container and file system features

The configuration removes these drivers:

- PCIe, ACPI, Xen and KVM
- TV tuners and video capture sticks
- sensors, sound chips, panels and touchscreens of other boards
- CAN, NFC and other field buses
- uncommon file systems

The board file also sets these values:

| Setting           | Value                  | Result                                              |
| ----------------- | ---------------------- | --------------------------------------------------- |
| `KERNEL_BTF`      | `no`                   | No debug info. BPF tools that need BTF do not work. |
| `EXTRAWIFI`       | `no`                   | No Wi-Fi drivers from outside the kernel, except `ssv6051` |
| `BOOTSIZE`        | `256`                  | `/boot` is 256 MiB, not 1024 MiB                    |
| `PACKAGE_LIST_RM` | `armbian-firstrun-gui` | No first-run wizard, `git` or fonts                 |

The image has 4 MiB of firmware, not 561 MiB.
The file `/etc/dpkg/dpkg.cfg.d/mxqpro-firmware` lists the firmware to keep.
To get all firmware, delete that file and install `armbian-firmware` again.

To add a driver, set the option in the configuration file of the kernel branch.

## Board package

A udev rule connects the network LED to the Ethernet port.
The rule file is `/etc/udev/rules.d/60-mxqpro-lan-led.rules`.
The image includes `ir-keytable`.
The board sets `BSPFREEZE` to `yes` by default.
