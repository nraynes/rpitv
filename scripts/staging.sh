#!/bin/bash

# Functions to setup the root filesystem partition staging tree.

# Setup Linux kernel image, modules, and device tree blobs.
function setup_kernel() {
    echo "Setting up kernel"
    cd "${d_kernel}"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2712_defconfig || throw "There was a problem defining the kernel configuration!"
    make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image modules dtbs || throw "There was a problem compiling the kernel!"
    mkdir -p "${d_rootfs}"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- INSTALL_MOD_PATH="${d_rootfs}" modules_install  || throw "There was a installing the kernel modules!"
}

# Setup basic binaries from Busybox.
function setup_busybox() {
    echo "Setting up busybox"
    cd "${d_tools}/busybox"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig || throw "There was a problem defining the busybox configuration!"
    make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- || throw "There was a problem compiling busybox!"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CONFIG_PREFIX="${d_rootfs}" install  || throw "There was a problem installing the busybox files!"
}

# Setup rootfs basic directory structure.
function setup_rootfs_dir_structure() {
    echo "Setting up root directory file structure"
    root_dirs=(dev proc sys etc root mnt tmp var/log run)
    for rdir in "${root_dirs[@]}"; do
        mkdir -p "${d_rootfs}/${rdir}"
    done
    chmod 1777 "${d_rootfs}/tmp"
}

# Setup the initial users and groups.
function setup_users_and_groups() {
    echo "Setting up users and groups"
    [ ! -f "${d_config}/rootfs/etc/passwd" ] && throw "${d_config}/rootfs/etc/passwd file not found!"
    [ ! -f "${d_config}/rootfs/etc/shadow" ] && throw "${d_config}/rootfs/etc/shadow file not found!"
    [ ! -f "${d_config}/rootfs/etc/group" ] && throw "${d_config}/rootfs/etc/group file not found!"

    # Setup users.
    cp "${d_config}/rootfs/etc/passwd" "${d_rootfs}/etc/passwd"

    # Setup passwords.
    cp "${d_config}/rootfs/etc/shadow" "${d_rootfs}/etc/shadow"
    chmod 600 "${d_rootfs}/etc/shadow"

    # Setup groups.
    cp "${d_config}/rootfs/etc/group" "${d_rootfs}/etc/group"
}

# Copy kernel image, device tree blobs, overlays, and setup boot config.
function prepare_bootfs() {
    echo "Preparing boot filesystem"
    mkdir -p "${d_bootfs}/overlays"
    if [ ! -f "${d_kernel}/arch/arm64/boot/Image" ] \
        || [ ! -f "${d_kernel}/arch/arm64/boot/dts/broadcom/bcm2712-rpi-5-b.dtb" ] \
        || [ ! -d "${d_kernel}/arch/arm64/boot/dts/overlays" ]; then
        throw "Linux kernel files not found!"
    fi
    [ ! -f "${d_config}/config.txt.in" ] && throw "${d_config}/config.txt.in file not found!"
    [ ! -f "${d_config}/cmdline.txt.in" ] && throw "${d_config}/cmdline.txt.in file not found!"

    cp "${d_kernel}/arch/arm64/boot/Image" "${d_bootfs}/kernel_2712.img"
    cp "${d_kernel}/arch/arm64/boot/dts/broadcom/bcm2712-rpi-5-b.dtb" "${d_bootfs}/"
    cp "${d_kernel}/arch/arm64/boot/dts/overlays/*.dtbo" "${d_bootfs}/overlays/"
    cp "${d_config}/config.txt.in" "${d_bootfs}/config.txt"
    cp "${d_config}/cmdline.txt.in" "${d_bootfs}/cmdline.txt"
}
