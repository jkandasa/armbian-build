# Remote control keys

Linux uses a remote control as a keyboard.
The image includes `ir-keytable`.
The image does not load a key file. Use these steps to add one.
A new image is not necessary.

The infrared keys work. The Bluetooth connection of the stock remote does not work.

The folder [ir-keymaps](ir-keymaps) has all key maps of the stock firmware.

| Key file | Remote | Codes start with | Tested |
| --- | --- | --- | --- |
| `m8291-f709.toml` | Remote of the box | `0x9f7` | 19 of 22 keys received |
| `m8291-fe01.toml` | Second remote | `0x1` | 24 codes received |
| `m8291-ff00.toml` | Unknown | `0x` and two digits | No |
| `m8291-1980.toml` | Unknown | `0x8019` | No |
| `m8291-5da0.toml` | Unknown | `0xa05d` | No |
| `m8291-8b01.toml` | Unknown | `0x18b` | No |

## 1. Find the key file

```bash
sudo ir-keytable -c -p nec -t
```

Press some buttons. Each button shows a `scancode`.
Compare the start of the code with the table.
Press Ctrl+C to stop.

## 2. Copy the key files to the box

Run this command on the computer, in this folder.

```bash
scp ir-keymaps/*.toml root@<box-ip>:/etc/rc_keymaps/
```

## 3. Load the keys

This example loads the remote of the box.

```bash
sudo ir-keytable -c -w /etc/rc_keymaps/m8291-f709.toml
sudo ir-keytable -t
```

Press the buttons. The output shows the key names.

`KEY_POWER` shuts down the box.
Remove that line from the key file if you do not want this.
In a text console, use `KEY_ENTER` in place of `KEY_OK`.

## 4. Load the keys at each boot

```bash
echo "hix5hd2-ir * m8291-f709.toml" | sudo tee -a /etc/rc_maps.cfg
sudo reboot
```

A udev rule of the `ir-keytable` package reads that file.
After the reboot, show the loaded keys.

```bash
sudo ir-keytable -r
```

## Use two remotes

Put both key maps in one file. Use that file in steps 3 and 4.

```bash
cd /etc/rc_keymaps
cat m8291-f709.toml m8291-fe01.toml | sudo tee m8291.toml > /dev/null
```

## Add a different remote

Copy a key file and replace the codes with the codes from step 1.
Use `variant = "nec"` for codes of up to four digits.
Use `variant = "necx"` for longer codes.
If step 1 shows no code, use `-p all`.
Then set `protocol` to the protocol that the output shows.
