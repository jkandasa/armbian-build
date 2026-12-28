# Remote control keys

Linux uses a remote control as a keyboard.
The device tree enables the IR receiver.
The image includes `ir-keytable`.
The kernel does not know the keys of your remote.
Use these steps to set the keys. A new image is not necessary.
These steps are not tested on the board.

## 1. Check the receiver

```bash
sudo ir-keytable
```

The output shows `rc0` with the driver `meson-ir`.
If another `rc` device has that driver, add `-s rcN` to the commands below.

## 2. Read the codes

```bash
sudo ir-keytable -c -p nec -t
```

Press each button. Write down each `scancode`.
Press Ctrl+C to stop.

If no code shows, try all protocols.

```bash
sudo ir-keytable -c -p all -t
```

## 3. Write the key file

Compare your codes with the [stock remotes](#stock-remotes).
Put your codes in `/etc/rc_keymaps/mxqpro.toml`.
This example is the stock remote `ff00`, type A.

```bash
sudo tee /etc/rc_keymaps/mxqpro.toml > /dev/null <<'EOF'
[[protocols]]
name = "mxqpro"
protocol = "nec"
[protocols.scancodes]
0x14 = "KEY_POWER"
0x1c = "KEY_MUTE"
0x0b = "KEY_VOLUMEUP"
0x58 = "KEY_VOLUMEDOWN"
0x48 = "KEY_HOME"
0x5c = "KEY_BACK"
0x01 = "KEY_MENU"
0x03 = "KEY_UP"
0x02 = "KEY_DOWN"
0x0e = "KEY_LEFT"
0x1a = "KEY_RIGHT"
0x07 = "KEY_OK"
EOF
```

`KEY_POWER` can shut down the box.
Remove that line if you do not want this.
In a text console, use `KEY_ENTER` in place of `KEY_OK`.

## 4. Load the keys

```bash
sudo ir-keytable -c -w /etc/rc_keymaps/mxqpro.toml
sudo ir-keytable -t
```

Press the buttons. The output shows the key names.

## 5. Load the keys at each boot

```bash
echo "meson-ir * mxqpro.toml" | sudo tee -a /etc/rc_maps.cfg
sudo reboot
```

A udev rule of the `ir-keytable` package reads that file.
After the reboot, show the loaded keys.

```bash
sudo ir-keytable -r
```

## Stock remotes

The stock firmware has these key tables.
The column title is the stock custom code.
Type A and type B have the same custom code, but different buttons.
The names use Linux keys in place of the Android keys.

| Key | `ff00`, type A | `ff00`, type B | `fe01` | `df00` |
| --- | --- | --- | --- | --- |
| `KEY_POWER` | `0x14` | `0x57` | `0x140` | `0xdf1c` |
| `KEY_MUTE` | `0x1c` | `0x5b` | `0x141` | `0xdf08` |
| `KEY_VOLUMEUP` | `0x0b` | `0x1b` | `0x118` | `0xdf4b` |
| `KEY_VOLUMEDOWN` | `0x58` | `0x58` | `0x110` | `0xdf4f` |
| `KEY_HOME` | `0x48` | `0x4e` | `0x111` | `0xdf03` |
| `KEY_BACK` | `0x5c` | `0x4d` | `0x119` | `0xdf0a` |
| `KEY_MENU` | `0x01` | `0x1a` | `0x14c` | `0xdf18` |
| `KEY_SETUP` | `0x18` | `0x4f` | `0x143` | `0xdf17`, `0xdf41` |
| `KEY_UP` | `0x03` | `0x43` | `0x116` | `0xdf1a` |
| `KEY_DOWN` | `0x02` | `0x0a` | `0x11a` | `0xdf48` |
| `KEY_LEFT` | `0x0e` | `0x06` | `0x151` | `0xdf47` |
| `KEY_RIGHT` | `0x1a` | `0x0e` | `0x150` | `0xdf07` |
| `KEY_OK` | `0x07` | `0x02` | `0x113` | `0xdf06` |
| `KEY_PREVIOUS` | - | `0x0f` | `0x159` | `0xdf5d` |
| `KEY_PLAYPAUSE` | - | `0x52` | `0x115` | - |
| `KEY_NEXT` | - | `0x4c` | `0x148` | `0xdf5c` |
| `KEY_NUMERIC_1` | `0x09` | `0x10` | `0x14e` | `0xdf54` |
| `KEY_NUMERIC_2` | `0x1d` | `0x11` | `0x10d` | `0xdf16` |
| `KEY_NUMERIC_3` | `0x1f` | `0x12` | `0x10c` | `0xdf15` |
| `KEY_NUMERIC_4` | `0x0d` | `0x13` | `0x14a` | `0xdf50` |
| `KEY_NUMERIC_5` | `0x19` | `0x14` | `0x109` | `0xdf12` |
| `KEY_NUMERIC_6` | `0x1b` | `0x15` | `0x108` | `0xdf11` |
| `KEY_NUMERIC_7` | `0x11` | `0x17` | `0x146` | `0xdf4c` |
| `KEY_NUMERIC_8` | `0x15` | `0x18` | `0x105` | `0xdf0e` |
| `KEY_NUMERIC_9` | `0x17` | `0x19` | `0x104` | `0xdf0d` |
| `KEY_NUMERIC_0` | `0x12` | `0x1d` | `0x101` | `0xdf0c` |
| `KEY_BACKSPACE` | `0x16` | `0x1e` | `0x142` | `0xdf10` |
