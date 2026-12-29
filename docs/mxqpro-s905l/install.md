# MXQ Pro S905L install and update

These steps are not tested on the board.
Keep a full eMMC backup before you write to the eMMC.

## Build the images

Build the `current` image. It uses kernel 7.3.

```bash
./compile.sh build BOARD=mxqpro-s905l BRANCH=current BUILD_DESKTOP=no BUILD_MINIMAL=yes KERNEL_CONFIGURE=no RELEASE=trixie
```

Build the `oldlts` image. It uses kernel 6.18.

```bash
./compile.sh build BOARD=mxqpro-s905l BRANCH=oldlts BUILD_DESKTOP=no BUILD_MINIMAL=yes KERNEL_CONFIGURE=no RELEASE=trixie
```

Build both images with one command.
The loop stops if a build fails.

```bash
for branch in oldlts current; do
	./compile.sh build BOARD=mxqpro-s905l BRANCH="$branch" BUILD_DESKTOP=no BUILD_MINIMAL=yes KERNEL_CONFIGURE=no RELEASE=trixie || break
done
```

Use `BRANCH=edge` for kernel 7.4.

The image files are under `output/images/`.
Each file name contains `Mxqpro-s905l` and the branch name.
Test the `current` image first.

## Write the image to an SD card

Find the SD card with `lsblk`.
Use the whole disk, for example `/dev/sdX`.
The write erases that whole disk.
If the image file ends with `.xz`, unpack the file first.

```bash
sudo dd if=IMAGE.img of=/dev/sdX bs=4M conv=fsync status=progress
```

## Start from the SD card

This procedure does not write the system to the eMMC.

1. Remove the power.
2. Insert the SD card.
3. Apply the power.

The stock U-Boot runs `s905_autoscript` from the SD card.
The script starts the mainline U-Boot from `u-boot.ext`.

If the box starts Android, hold the button while you apply the power.
The stock U-Boot then runs `aml_autoscript`.
That script changes the stock U-Boot environment on the eMMC.

Log in as `root`.
The initial password is `1234`.
Connect the debug UART at 115200 baud to see the boot log.

## If the mainline U-Boot does not start

Use the U-Boot of the Armbian `aml-s9xx-box` board for a test.
That U-Boot started this box in July 2025.
Run these commands on the host, in the build directory.
Set the mount point of the first SD card partition.

```bash
boot=/run/media/$USER/armbi_boot
cp "$boot/u-boot.ext" u-boot.ext.mxqpro
cp config/optional/boards/aml-s9xx-box/_packages/bsp-cli/boot/u-boot-s905x-s912 "$boot/u-boot.ext"
sync
```

If the box then starts Linux, the fault is in the board U-Boot.

## Back up the eMMC

Start the box from the SD card.
Run `lsblk`.
The eMMC is the disk with `boot0` and `boot1`.
Write the backup to a USB disk.

```bash
sudo dd if=/dev/mmcblkX bs=4M status=progress | gzip > /mnt/usb/mxqpro-s905l-emmc.img.gz
```

## Install to the eMMC

This procedure erases Android.
The procedure keeps the stock bootloader and its settings.
The first 1000 MiB of the eMMC stay unused for that reason.

1. Start the box from the SD card.
2. Make the eMMC backup.
3. Open a root shell with `sudo -i`.
4. Find the eMMC with `lsblk`. Set its name.

```bash
EMMC=/dev/mmcblkX
```

5. Do these checks.

```bash
ls ${EMMC}boot0
findmnt -no SOURCE /
dd if=$EMMC bs=1M skip=628 count=8 status=none | grep -ac start_emmc_autoscript
```

The first command must show the eMMC boot area.
The second command must not show the eMMC.
The third command must show a number larger than 0.
If the third command shows 0, start the box again with the button held.
That start runs `aml_autoscript`, which adds the settings.

6. Make the partitions and the file systems.

```bash
printf 'label: dos\nstart=1000MiB, size=256MiB, type=c\nstart=1256MiB, type=83\n' | sfdisk --wipe never $EMMC
mkfs.vfat -F 32 ${EMMC}p1
mkfs.ext4 -F ${EMMC}p2
```

7. Copy the system.

```bash
mkdir -p /mnt/emmc
mount ${EMMC}p2 /mnt/emmc
rsync -aAXHx / /mnt/emmc/
mount ${EMMC}p1 /mnt/emmc/boot
rsync -rt /boot/ /mnt/emmc/boot/
```

8. Set the new file system IDs.

```bash
sed -i "s/$(findmnt -no UUID /)/$(blkid -s UUID -o value ${EMMC}p2)/; s/$(findmnt -no UUID /boot)/$(blkid -s UUID -o value ${EMMC}p1)/" /mnt/emmc/etc/fstab /mnt/emmc/boot/armbianEnv.txt
cat /mnt/emmc/etc/fstab /mnt/emmc/boot/armbianEnv.txt
umount /mnt/emmc/boot /mnt/emmc
poweroff
```

9. Remove the SD card.
10. Apply the power.

Do not use the bootloader option of `armbian-install`.
That option replaces the stock bootloader.

## Replace the stock bootloader

This procedure is optional.
This procedure erases the eMMC and replaces the stock bootloader.
A bad write can stop the boot.
No test of this procedure is complete.

1. Start the box from the SD card.
2. Copy the image file to the box.
3. Confirm the eMMC name with `lsblk`.
4. Write the image to the eMMC.

```bash
sudo dd if=IMAGE.img of=/dev/mmcblkX bs=4M conv=fsync status=progress
```

5. Remove the power.
6. Remove the SD card.
7. Apply the power.

## Restore the stock Android

Start the box from the SD card.
Write the backup to the eMMC.

```bash
gunzip -c /mnt/usb/mxqpro-s905l-emmc.img.gz | sudo dd of=/dev/mmcblkX bs=4M conv=fsync status=progress
```

## Package freeze

The official kernel packages omit the MXQ Pro device tree.
`apt upgrade` can replace the board kernel.
The box then does not boot.

The board sets `BSPFREEZE=yes`.
The image build then runs `apt-mark hold` on the board packages.
Do not unfreeze them for `apt upgrade`.
The freeze does not hold the Debian packages.

Show the frozen packages.

```bash
apt-mark showhold
```

## Upgrade the kernel on a running board

Read the running branch from `uname -r`.
Build the same branch on the host.

For `current`:

```bash
./compile.sh kernel BOARD=mxqpro-s905l BRANCH=current KERNEL_CONFIGURE=no
```

For `oldlts`:

```bash
./compile.sh kernel BOARD=mxqpro-s905l BRANCH=oldlts KERNEL_CONFIGURE=no
```

Copy the `linux-image` and `linux-dtb` debs from `output/debs/` to the board.
Use debs with the same version.

Set `branch` to `current` or `oldlts`.

```bash
branch=current
sudo apt-mark unhold linux-image-$branch-meson64 linux-dtb-$branch-meson64
sudo dpkg -i linux-image-$branch-meson64_*.deb linux-dtb-$branch-meson64_*.deb
sudo apt-mark hold linux-image-$branch-meson64 linux-dtb-$branch-meson64
sudo reboot
```

## First checks on the board

```bash
free -h
cat /sys/firmware/devicetree/base/model; echo
ls /sys/class/leds
sudo ir-keytable
aplay -l
lsmod | grep ssv6051
ip link
```

The memory is about 1 GiB.
The model is `MXQ Pro (S905L)`.
The LED list has `power` and `lan`.
The module list has `ssv6051`.
Set the remote keys with [ir-remote.md](ir-remote.md).
