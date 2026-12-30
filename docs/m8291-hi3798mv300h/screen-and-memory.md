# Screen mode and video memory

Two values in `/boot/boot.cmd` set the screen mode and the video memory.
Both values are in the line that starts with `setenv bootargs`.

## Change a value

1. Make a copy: `sudo cp /boot/boot.cmd /boot/boot.cmd.bak`
2. Edit the file: `sudo nano /boot/boot.cmd`
3. Make the start script again:

   ```bash
   sudo mkimage -C none -A arm -T script -d /boot/boot.cmd /boot/boot.scr
   ```

4. Restart the box.

On a system that runs from the eMMC, run `sudo m8291-emmc-boot-update` in step 3.

If the box does not start, copy `boot.cmd.bak` to `boot.cmd` on a PC. Then do step 3 on the PC.

## Screen mode

The image starts Full HD and 4K screens with 1080p.
Linux uses the highest 1080p rate of the screen. This is usually 60 Hz.

| Mode | Value |
| --- | --- |
| 1080p, highest rate (default) | `video=HDMI-A-1:1920x1080` |
| 1080p at 30 Hz | `video=HDMI-A-1:1920x1080@30` |
| 4K at 30 Hz | `video=HDMI-A-1:3840x2160@30` |
| 720p at 60 Hz | `video=HDMI-A-1:1280x720@60` |
| The preferred mode of the screen | Remove the `video=` value |

Use a mode that the screen has. This command shows the sizes:

```bash
cat /sys/class/drm/card*-HDMI*/modes
```

A screen without 1080p can stay black. Remove the `video=` value for that screen.

Not all screens have 1080p at 30 Hz. The 4K test screen does not have it.
4K at 60 Hz does not work.

A 60 fps film shows only 30 fps on a 30 Hz mode.

## CPU and memory use

These are test results with GStreamer and `cma=448M`. 100 % is the full load of all four cores.

| Screen mode | Film | CPU | Video memory | Available memory |
| --- | --- | --- | --- | --- |
| 1080p at 60 Hz | None | 0.2 % | 103 MiB | 653 MiB |
| 1080p at 60 Hz | 1080p, 60 fps | 8 % | 211 MiB | 507 MiB |
| 1080p at 60 Hz | 4K, 30 fps | 20 % | 438 MiB | 213 MiB |
| 4K at 30 Hz | None | 0.2 % | 78 MiB | 657 MiB |
| 4K at 30 Hz | 1080p, 60 fps | 11 % | 211 MiB | 507 MiB |
| 4K at 30 Hz | 4K, 30 fps | 20 % | 434 MiB | 216 MiB |

The 1080p tests kept the 4K console in memory.
With 1080p from the start, the console uses about 25 MiB less.

## Video memory

The kernel reserves 64 MiB for video. This default is for a box without a screen.
It is too small for films. Increase the value before you play video.

With 64 MiB, a 1080p film can start soon after a restart. It does not start when files fill the memory.
A 4K film does not start.

| Use | Value | Status |
| --- | --- | --- |
| No screen, or a text console | No value, 64 MiB | Default |
| 1080p films | `cma=256M` | Tested, also with full memory |
| 4K films | `cma=448M` | Tested |

1. Open `/boot/boot.cmd`.
2. Add the value at the end of the `setenv bootargs` line. This is an example for 4K films:

   ```
   setenv bootargs console=tty1 ... video=HDMI-A-1:1920x1080 cma=448M
   ```

3. Make the start script and restart the box, see [Change a value](#change-a-value).
4. Check the result:

   ```bash
   grep Cma /proc/meminfo
   ```

   `CmaTotal` is the reserved memory. `CmaFree` is the free part.

To go back to the default, remove the `cma=` value.

Linux can lend free video memory to programs.
Thus `available` in `free -m` includes this memory.
The kernel itself cannot use this area for its own data. A smaller area gives the kernel more memory.

This command shows the size of the screen picture in bytes:

```bash
sudo sh -c 'grep size= /sys/kernel/debug/dri/*display*/framebuffer'
```

If the area is too small, a film does not start.
The kernel log then shows `alloc failed`.
