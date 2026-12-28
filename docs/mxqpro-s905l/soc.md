# MXQ Pro S905L SoC and board

The SoC is an Amlogic S905L, GXL family, revision `21:e (c2:2)`.
The CPU is a quad-core Cortex-A53, 64-bit.
The GPU is a Mali-450 with 3 pixel processors.
The model string is `MXQ Pro (S905L)`.
The compatible string is `mxq,mxqpro`.
The board follows the Amlogic P212 reference.

## Memory and clocks

The board has 1 GiB LPDDR3, one rank, at 792 MHz.
The stock BL2 starts the CPU at 1.2 GHz.
The stock BL2 sets VCCK and VDDEE to 1070 mV.
Armbian limits the CPU to 1.2 GHz.
The P212 test ran at up to 1536 MHz. That speed has no stress test.

## Pins

The stock device tree supplies the pins.

| Signal          | Pin        | Polarity    | Linux use                       |
| --------------- | ---------- | ----------- | ------------------------------- |
| eMMC reset      | `BOOT_9`   | Active low  | `mmc-pwrseq-emmc`               |
| SD card detect  | `CARD_6`   | Active low  | `cd-gpios`                      |
| Power LED       | `GPIODV_24` | Active low | `/sys/class/leds/power`         |
| Network LED     | `GPIOAO_9` | Active low  | `/sys/class/leds/lan`           |
| Button          | `GPIOAO_2` | Active low  | `KEY_POWER`                     |
| Audio mute      | `GPIOH_5`  | Low is mute | Amplifier enable                |
| Wi-Fi power     | `GPIOX_6`  | Active low  | `mmc-pwrseq-simple`             |
| Wi-Fi wake      | `GPIOX_7`  | -           | Not used                        |
| Wi-Fi 32 kHz    | `GPIOX_16` | -           | PWM E                           |
| Bluetooth reset | `GPIOX_17` | -           | Not used                        |

The stock LED driver reads the polarity from the GPIO flag.
The driver code confirms that a low pin turns the LED on.
The `led_active_low` property has no effect in the stock kernel.

## Storage and boot

The SDIO radio is on `sd_emmc_a`.
The SD card is on `sd_emmc_b`, 4 bits.
The eMMC is on `sd_emmc_c`, 8 bits.
The eMMC is an `M72808`, 7.13 GiB.
The eMMC runs at 50 MHz DDR. HS200 fails with error -74.

The box starts the bootloader on the eMMC.
The stock U-Boot then looks for `s905_autoscript` on SD, and then on USB.

| Part of the stock bootloader | eMMC offset | Size      |
| ---------------------------- | ----------- | --------- |
| BL2                          | `0x200`     | `0xc000`  |
| FIP header                   | `0xc200`    | `0x4000`  |
| BL30                         | `0x10200`   | `0x7600`  |
| BL301                        | `0x18200`   | `0x2600`  |
| BL31                         | `0x1c200`   | `0x2c600` |
| BL33, stock U-Boot           | `0x4c200`   | `0x62e00` |

## Ethernet

Ethernet is 10/100 Mbit/s.
Ethernet uses the internal GXL PHY in RMII mode.

## Wi-Fi and Bluetooth

The chip is not identified.
Linux finds an SDIO card on `sd_emmc_a`.
No driver of kernel 6.12.40 loaded for that card.
The stock image has drivers for about 20 Wi-Fi chips.
Read the chip marking, or run this command on the board.

```bash
cat /sys/bus/sdio/devices/*/uevent
```

## IR receiver

The receiver is on the `ir` controller of the SoC.
The stock remotes use NEC.
Read [ir-remote.md](ir-remote.md) for the key codes.

## Serial port

The debug UART is `uart_AO`.
The speed is 115200 baud.
Linux uses the name `ttyAML0`.

## Stock eMMC layout

The Amlogic partition table is at 36 MiB.

| Name         | Offset       | Size         |
| ------------ | ------------ | ------------ |
| `bootloader` | `0x0`        | `0x400000`   |
| `reserved`   | `0x2400000`  | `0x4000000`  |
| `cache`      | `0x6c00000`  | `0x20000000` |
| `env`        | `0x27400000` | `0x800000`   |
| `logo`       | `0x28400000` | `0x2000000`  |
| `recovery`   | `0x2ac00000` | `0x2000000`  |
| `rsv`        | `0x2d400000` | `0x800000`   |
| `tee`        | `0x2e400000` | `0x800000`   |
| `crypt`      | `0x2f400000` | `0x2000000`  |
| `misc`       | `0x31c00000` | `0x2000000`  |
| `boot`       | `0x34400000` | `0x2000000`  |
| `system`     | `0x36c00000` | `0x60000000` |
| `data`       | `0x97400000` | `0x130c00000` |
