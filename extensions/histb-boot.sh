#!/usr/bin/env bash
# @description Adds the boot programs for HiSilicon set-top boxes to `/boot/histb`. The stock bootloader starts `stage1.bin`, and `stage1.bin` starts the TF-A `bl31.bin`. Both programs run from RAM.

function add_host_dependencies__histb_boot() {
	EXTRA_BUILD_DEPS+=("cross-armhf::gcc-arm-linux-gnueabi")
}

# The tool hooks do not run with BOOTCONFIG=none. Thus the build is here.
function pre_install_kernel_debs__histb_build_boot_programs() {
	declare tfa_dir="${SRC}/cache/sources/histb-tf-a"
	declare stage1_dir="${SRC}/cache/sources/histb-stage1"

	fetch_from_repo "${GITHUB_SOURCE}/histb-mainline/arm-trusted-firmware" "histb-tf-a" "commit:b5bc39caf4740e12d30135a35a2c355476eb5171"
	fetch_from_repo "${GITHUB_SOURCE}/histb-mainline/histb-stage1" "histb-stage1" "commit:7c5cb00ccfd1e9a3a10d15341a03991ed448f1c0"

	display_alert "${BOARD}" "Building BL31 and stage1" "info"
	run_host_command_logged make -C "${tfa_dir}" distclean
	run_host_command_logged make -C "${tfa_dir}" PLAT=hi3798mv200h RESET_TO_BL31=1 \
		CROSS_COMPILE=aarch64-linux-gnu- bl31
	run_host_command_logged make -C "${stage1_dir}" clean
	# The compiler default is older than ARMv7.
	run_host_command_logged make -C "${stage1_dir}" ACROSS=arm-linux-gnueabi- \
		"CC='arm-linux-gnueabi-gcc -march=armv7-a'" build/hi3798mv200h/stage1.bin

	# The memory layout in the boot script and in the device tree sets these limits.
	histb_check_size "${stage1_dir}/build/hi3798mv200h/stage1.bin" 4096
	histb_check_size "${tfa_dir}/build/hi3798mv200h/release/bl31.bin" 81920

	cd "${SRC}" || exit_with_error "Could not cd to ${SRC}"
}

# $1 file, $2 maximum size in bytes
function histb_check_size() {
	[[ -s "$1" ]] || exit_with_error "Boot program is missing or empty" "$1"
	declare -i size
	size="$(stat -c %s "$1")"
	if ((size > $2)); then
		exit_with_error "Boot program is too large: ${size} bytes, limit $2" "$1"
	fi
}

function pre_umount_final_image__histb_install_boot_programs() {
	display_alert "${BOARD}" "Installing BL31 and stage1 to /boot/histb" "info"
	run_host_command_logged mkdir -p "${MOUNT}/boot/histb"
	run_host_command_logged cp -v "${SRC}/cache/sources/histb-stage1/build/hi3798mv200h/stage1.bin" "${MOUNT}/boot/histb/stage1.bin"
	run_host_command_logged cp -v "${SRC}/cache/sources/histb-tf-a/build/hi3798mv200h/release/bl31.bin" "${MOUNT}/boot/histb/bl31.bin"
}
