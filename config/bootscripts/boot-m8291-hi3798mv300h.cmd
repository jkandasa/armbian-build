mw.l 0x005efff8 0x00c00000
mw.l 0x005efffc 0x3f400000
setenv bootargs console=tty1 console=ttyAMA0,115200n8 root=LABEL=armbi_root rootwait rw rootfstype=ext4 loglevel=4 consoleblank=0 video=HDMI-A-1:1920x1080
fatload usb 0:1 0x02000000 histb/stage1.bin
fatload usb 0:1 0x02001000 histb/bl31.bin
fatload usb 0:1 0x02016000 dtb/hisilicon/hi3798mv300h-m8291.dtb
fatload usb 0:1 0x08000000 Image
fatload usb 0:1 0x10000000 uInitrd
setexpr initrd_end 0x10000000 + ${filesize}
fdt addr 0x02016000
fdt resize
fdt chosen 0x10000040 ${initrd_end}
go 0x02000000
