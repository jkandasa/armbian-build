# M8291 build, install, upgrade and backup

The system runs from a microSD card in a USB card reader.
The stock bootloader and Android stay on the eMMC.
It can also run from the eMMC, see [Install on the eMMC](#install-on-the-emmc).

Do not run `armbian-install`, and do not use the installer in `armbian-config`.
The stock bootloader starts at the first byte of the eMMC.
The installer writes a partition table there. The box then does not start, also not from the card.
See [the eMMC layout](soc.md#emmc-layout).
The banner after the login shows this warning.
The image blocks both installers. They show `BLOCKED` and stop.
The block does not stop tools such as `dd`, `fdisk` or `parted`.

## eMMC write protection

Linux locks the eMMC at each start. All programs can read the eMMC, but they cannot write to it.
The lock also stops the installer in `armbian-config`.
The file `/etc/udev/rules.d/60-m8291-emmc-readonly.rules` sets the lock.

Show the lock. The value `1` means locked:

```bash
cat /sys/block/mmcblk0/force_ro
```

Unlock the eMMC only for a tested procedure. The lock returns at the next start:

```bash
echo 0 | sudo tee /sys/block/mmcblk0/force_ro
```

The lock does not stop the commands of the bootloader, such as `saveenv`.
Do not start Android with the card connected.

## Kernel branches

| Branch | Kernel | Status |
| --- | --- | --- |
| `edge` | 7.4 | Supported |
| `current` | 7.3 | Not tested on the box |

Use `edge` for normal use. Test `current` from a card first.

## Build the image

Build the `edge` image:

```bash
./compile.sh build BOARD=m8291-hi3798mv300h BRANCH=edge RELEASE=trixie BUILD_MINIMAL=no BUILD_DESKTOP=no KERNEL_CONFIGURE=no
```

Build the `current` image:

```bash
./compile.sh build BOARD=m8291-hi3798mv300h BRANCH=current RELEASE=trixie BUILD_MINIMAL=no BUILD_DESKTOP=no KERNEL_CONFIGURE=no
```

Use `BUILD_MINIMAL=yes` for a smaller image with fewer tools.

The image file is in `output/images/`.
The file name contains `M8291-hi3798mv300h` and the branch.

## Write the image to a card

Find the card with `lsblk`. Use the whole disk, for example `/dev/sdX`.
This command erases that disk. It is not necessary to format the card first.

```bash
sudo umount /dev/sdX?
sudo dd if=IMAGE.img of=/dev/sdX bs=4M conv=fsync,nocreat status=progress
```

`nocreat` stops `dd` if the card is not connected.

If `dd` stops after 4 MiB with `No space left on device`, `/dev/sdX` can be a normal file.
This happens if a program writes to `/dev/sdX` without a card. Check the first letter:

```bash
ls -l /dev/sdX
```

A disk shows `b`. A file shows `-`. To correct it, remove the card reader and delete the file:

```bash
[ -f /dev/sdX ] && sudo rm /dev/sdX
```

Then connect the card reader and find the card again.

## Open the serial port

Connect the USB serial adapter of the box to the computer. The speed is 115200 baud.

```bash
sudo picocom -b 115200 /dev/ttyUSB0
```

To exit, press Ctrl+A and then Ctrl+X. You can also use `screen`:

```bash
sudo screen /dev/ttyUSB0 115200
```

To exit, press Ctrl+A, then K, then Y.

- Find the port with `ls /dev/ttyUSB*`. The number can be different.
- Press Enter if the screen is empty.
- Only one program can use the port at a time.

## Start from the card

The first start needs a serial connection.
Without these commands, the box starts Android.
See [Start from the card automatically](#start-from-the-card-automatically) for the next starts.

1. [Open the serial port](#open-the-serial-port).
2. Connect the card reader to a USB port.
3. Apply the power and press Ctrl+C until the prompt `fastboot#` shows.
4. Run these commands:

```
usb start
mw.l 0x005efff8 0x00c00000
mw.l 0x005efffc 0x3f400000
fatload usb 0:1 0x1000000 boot.scr
source 0x1000000
```

The two `mw.l` commands let the bootloader use the RAM.
They change only RAM. A reset restores the values.

Log in as `root`. The initial password is `1234`.

### If Android started with the card connected

Android changes the owner of the top folder on the card.
Some services, such as `systemd-resolved`, then fail with `Permission denied`.
Run this command on the box and restart the box:

```bash
sudo chown root:root / && sudo chmod 755 /
```

Android also makes the folder `/Android`. You can delete that folder.

## Start from the card automatically

The setting `bootcmd` on the eMMC selects the system.
The stock value starts Android. The new value looks for the card first.
If the bootloader does not find `boot.scr` on a card, it starts Android.

This procedure writes only the bootloader settings on the eMMC.
Make an eMMC backup first. Do not remove the power during `saveenv`.

1. Stop at the prompt `fastboot#`, as in [Start from the card](#start-from-the-card).
2. Write down the stock value:

```
printenv bootcmd
```

3. Set the new value. The part from `mmc read` is the stock value of the tested box.
   If your stock value is different, use your value. Use single quotes.

```
setenv bootcmd 'mw.l 0x100000 0 10; usb start; fatload usb 0:1 0x100000 boot.scr; source 0x100000; mmc read 0 0x1FFBFC0 0x37000 0xC800; mmc read 0 0x3FFBFC0 0x18000 0x3C; bootm 0x1FFBFC0 - 0x3FFC000'
```

4. Test the value. Armbian must start.

```
run bootcmd
```

5. Restart the box, stop at the prompt again and do step 3 again.
6. Remove the values that the bootloader made for this start. Then save.

```
setenv ethaddr
setenv ethact
setenv api_address
setenv ver
saveenv
reset
```

The bootloader also changes `androidboot.serialno` in `bootargs` to `_VERSION`.
The stock value of the tested box is `0123456789`. Only Android uses it.
To keep the stock text, set `bootargs` with that value before `saveenv`.

The first `mw.l` clears an old start script from the RAM.
This bootloader does not know `if`. It continues with the next command after an error.

To go back, set `bootcmd` to the stock value and run `saveenv`.

## Install on the eMMC

The box then starts without the card. The image has these tools:

| Tool | Use |
| --- | --- |
| `m8291-emmc-install` | Copies the running system from the card to the eMMC |
| `m8291-emmc-autostart` | Sets the start command and erases the Android start files. The installer runs it. |
| `m8291-emmc-boot-update` | Writes the kernel and the start settings on the eMMC again |

Run a tool with `--help` to see its options.

- The installation erases Android and all its data. Only the backup can restore Android.
- In the first 210 MiB, the tool changes the start command and erases `recovery`, `recoverybak`, `boot` and `dtbo`.
  All other areas there stay. The bootloader can write to some of them.
- The space for the system is about 6.6 GiB.

1. Make an [eMMC backup](#back-up-the-emmc). Keep it on a different computer.
2. Start the box from the card. Set up the system, and stop programs that write much data.
3. Start the installer. Use `--exclude` for large folders. You can use it more than one time.

```bash
sudo m8291-emmc-install --emmc
```

4. Type `ERASE ANDROID` to continue. Do not remove the power until the tool shows `Done`.
5. Turn off the box, remove the card and turn on the box.
6. Log in and run this command. The result must be `/dev/mmcblk0p2`.

```bash
findmnt -n -o SOURCE /
```

If the tool shows `THE PROTECTED AREA CHANGED`, do not remove the power. Write the backup first.

The box starts from the card if a card is connected. If not, it starts from the eMMC.
Thus you can start from a new card and install again. A serial connection is not necessary.

Show the start command:

```bash
sudo m8291-emmc-autostart --show
```

### Start from the eMMC with a serial connection

Use this if the box does not start from the eMMC.
Stop at the prompt `fastboot#`, as in [Start from the card](#start-from-the-card). These commands save nothing.

```
mmc read 0 0x100000 0x69000 0x10
source 0x100000
```

### Change a setting or the kernel on the eMMC

The start settings are in `/boot/boot.cmd`, as on the card.
Do not use `mkimage` on the eMMC system. Run this command after a change:

```bash
sudo m8291-emmc-boot-update
```

Run it also after a kernel upgrade, when both packages are installed. Then restart the box.
The tool uses only the `setenv bootargs` line. It sets `root=` itself.

The eMMC lock is not active on a system that runs from the eMMC.
Never run `armbian-install` or the installer in `armbian-config` there.
The image blocks both, but `dd`, `fdisk` and `parted` can still erase the bootloader.

## Upgrade the Debian packages

```bash
sudo apt update
sudo apt upgrade
```

The image freezes the board packages, such as the kernel and the firmware.
The Armbian server does not have a kernel for this board.
Do not unfreeze these packages for `apt upgrade`.

Show the frozen packages:

```bash
apt-mark showhold
```

## Upgrade the kernel

Make a copy of the card first. A bad kernel can stop the start.

1. Build the kernel packages on the computer.

```bash
./compile.sh kernel BOARD=m8291-hi3798mv300h BRANCH=edge KERNEL_CONFIGURE=no
```

2. Copy the new `linux-image-edge-histb` and `linux-dtb-edge-histb` files from `output/debs/` to the box.
   Use two files with the same version.
3. Install the files on the box.

```bash
sudo apt-mark unhold linux-image-edge-histb linux-dtb-edge-histb
sudo dpkg -i linux-image-edge-histb_*.deb linux-dtb-edge-histb_*.deb
sudo apt-mark hold linux-image-edge-histb linux-dtb-edge-histb
```

4. Check that these files exist and are new. The eMMC system does not use `uInitrd`.

```bash
ls -l /boot/Image /boot/uInitrd /boot/dtb/hisilicon/hi3798mv300h-m8291.dtb
```

5. On a system that runs from the eMMC, run `sudo m8291-emmc-boot-update`.
6. Restart the box.

### Change between edge and current

Use the same steps, with the files of the other branch.
For `current`, build with `BRANCH=current` and install `linux-image-current-histb` and `linux-dtb-current-histb`.
The old kernel stays installed. The last installed kernel starts.

To go back, install the files of the old branch again. Then do steps 4 to 6.
If the new kernel does not start, start from the card.

### Files that the upgrade does not change

This upgrade does not change the start script or the files in `/boot/histb`.
To update the start script, copy `config/bootscripts/boot-m8291-hi3798mv300h.cmd` to `/boot/boot.cmd`.
Then run `mkimage` as in [Show the kernel messages](#show-the-kernel-messages).
Write a new image to get changes to the files in `/boot/histb`.

## First checks

```bash
uname -r
cat /proc/device-tree/model; echo
free -h
aplay -l
ip link
sudo ir-keytable
bluetoothctl show
```

The model is `M8291 Hi3798MV300H`. The memory is about 1 GB.

## Show the kernel messages

The start hides most kernel messages. Read them after the start:

```bash
sudo dmesg
```

To show them during the start, change `loglevel=4` to `loglevel=7` in `/boot/boot.cmd`.
Then make the script again:

```bash
sudo mkimage -C none -A arm -T script -d /boot/boot.cmd /boot/boot.scr
```

## Back up the eMMC

Do this before any write to the eMMC.
Run `lsblk`. The eMMC is the disk with `boot0` and `boot1`.
Use a disk with sufficient free space.

```bash
sudo dd if=/dev/mmcblk0 bs=4M status=progress | gzip > /mnt/usb/m8291-emmc.img.gz
gunzip -c /mnt/usb/m8291-emmc.img.gz | sha256sum
```

Write down the checksum. Keep the backup on a different computer.

## Restore the factory firmware

You need your own [eMMC backup](#back-up-the-emmc). This erases the system on the eMMC.

1. Start the box from the card. The result of this command must be `/dev/sda2`:

```bash
findmnt -n -o SOURCE /
```

2. Copy the unpacked backup to the box, for example to `/root/m8291-emmc.img`.
   The card needs 7.5 GB of free space.
3. Check the file. The size must be `7474249728`. The checksum must be the checksum of the backup.

```bash
stat -c %s /root/m8291-emmc.img
sha256sum /root/m8291-emmc.img
```

4. Write the backup. Do not remove the power.

```bash
echo 0 | sudo tee /sys/block/mmcblk0/force_ro
sudo dd if=/root/m8291-emmc.img of=/dev/mmcblk0 bs=1M skip=1 seek=1 conv=fsync status=progress
```

`skip=1 seek=1` keeps the first 1 MiB. The bootloader is there, and the tools in this image do not change it.
Without these options, a power failure can destroy the bootloader. The box then does not start.

5. Check the eMMC before a restart. The checksum must be the same as in step 3.

```bash
echo 1 | sudo tee /sys/block/mmcblk0/force_ro
sudo dd if=/dev/mmcblk0 bs=1M iflag=direct status=none | sha256sum
```

If the checksum is different, do not restart. Do step 4 again.

6. Turn off the box, remove the card and turn on the box. Android starts.

The factory start command does not look for a card.
Use the serial port for the next [start from the card](#start-from-the-card).
