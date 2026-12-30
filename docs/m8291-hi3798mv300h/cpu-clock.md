# Higher CPU clock

The CPU runs at up to 1200 MHz by default.
The kernel also has a boost clock of 1350 MHz. The boost clock is off.

Add a heatsink or a fan before you use the boost clock.
Without them, the box reaches 95 °C after 2 to 3 minutes of full load.
Linux then lowers the clock.

The boost clock ran without errors in short tests on one box.
A long stability test with better cooling is not done.
A box that is not stable can stop or damage files. Make a backup first.

## Try the boost clock

These commands work until the next restart. Run them as `root`.

```bash
echo 1 > /sys/devices/system/cpu/cpufreq/boost
echo 1350000 > /sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq
```

## Check the clock and the temperature

```bash
cat /sys/devices/system/cpu/cpufreq/policy0/scaling_boost_frequencies
sudo armbianmonitor -m
```

The first command shows `1350000`.

Test the box with full load for 10 minutes:

```bash
sudo apt install stress-ng
stress-ng --cpu 4 --cpu-method all --verify -t 600
```

The result must show `failed: 0`.

## Keep the boost clock

Change these two lines in `/etc/default/cpufrequtils`:

```
MAX_SPEED=1350000
BOOST=true
```

Then restart the box.

## Go back to 1200 MHz

Set the two lines to the default values and restart the box:

```
MAX_SPEED=1200000
BOOST=false
```

## Set the boost clock in the image

Add these lines to `config/boards/m8291-hi3798mv300h.tvb` before the build:

```bash
CPUMAX=1350000
CPUBOOST="true"
```

## Limits

The clock driver refuses more than 1350 MHz.
These two files contain the limits:

| File in `patch/kernel/archive/histb-7.4/` and `histb-7.3/` | Setting |
| --- | --- |
| `852-clk-hi3798mv200-change-the-CPU-clock-through-the-CPU-PLL.patch` | `HI3798MV200_CPU_RATE_MAX` |
| `dt/hi3798mv300h-m8291.dts` | `cpu_opp_table`, `turbo-mode` |

The CPU voltage is fixed. Linux cannot increase it.
