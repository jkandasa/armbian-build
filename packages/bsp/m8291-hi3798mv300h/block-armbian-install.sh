# Block the Armbian installer. It erases the stock bootloader of this box.
# This file replaces config.runtime.sh, the last file that armbian-config loads.
source /usr/lib/armbian-config/config.runtime.sh.orig

m8291_installer_blocked() {
	echo "BLOCKED: this installer erases the bootloader of this box." >&2
	echo "To install on the eMMC, start from the SD card and run: m8291-emmc-install --emmc" >&2
	# The menu clears the screen.
	[[ -z "${INPUTMODE}" && -t 0 && -t 2 ]] && read -r -p "Press Enter to continue." < /dev/tty
	return 1
}

# armbian-install and the armbian-config menu use module_partitioner. Its helpers can also run through --api.
for m8291_function in module_partitioner $(compgen -A function partitioner_); do
	eval "${m8291_function}() { m8291_installer_blocked; }"
done
unset m8291_function
