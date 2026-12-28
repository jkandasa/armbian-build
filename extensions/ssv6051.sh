# @description Builds the iComm SV6051P SDIO Wi-Fi driver. The module name is ssv6051. Firmware comes from armbian-firmware.

#
# SPDX-License-Identifier: GPL-2.0
# This file is a part of the Armbian Build Framework https://github.com/armbian/build/
#

# The rockchip kernels carry the driver patch. This extension uses the same patch for other families.
function custom_kernel_config__ssv6051() {
	declare patch_file="${SRC}/patch/kernel/archive/rockchip-${KERNEL_MAJOR_MINOR}/patches.armbian/wifi-driver-ssv6051.patch"
	[[ -f "${patch_file}" ]] ||
		exit_with_error "No ssv6051 driver patch for kernel ${KERNEL_MAJOR_MINOR}" "${patch_file}"
	kernel_config_modifying_hashes+=("ssv6051_patch=$(sha256sum "${patch_file}" | cut -d' ' -f1)")
	[[ ! -f .config ]] && return 0

	declare wireless_dir="${kernel_work_dir}/drivers/net/wireless"
	if ! grep -q 'ssv6051/Kconfig' "${wireless_dir}/Kconfig"; then
		display_alert "SV6051P" "adding ssv6051 driver" "info"
		run_host_command_logged rm -rf "${wireless_dir}/ssv6051"
		run_host_command_logged patch --batch -p1 -d "${kernel_work_dir}" -i "${patch_file}"
	fi

	kernel_config_set_m CONFIG_SSV6051
}

function post_family_tweaks__ssv6051_check() {
	declare fw_file module_path
	for fw_file in ssv6051-sw.bin ssv6051-wifi.cfg; do
		[[ -f "${SDCARD}/lib/firmware/${fw_file}" ]] ||
			exit_with_error "SV6051P firmware missing" "${SDCARD}/lib/firmware/${fw_file}"
	done
	module_path="$(find "${SDCARD}/lib/modules" -name 'ssv6051.ko*' -print -quit)"
	[[ -n "${module_path}" ]] || exit_with_error "SV6051P module missing" "ssv6051.ko"
}
