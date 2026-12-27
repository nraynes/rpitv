#!/bin/bash

# Functions to setup the root filesystem partition staging tree.

# Setup Linux kernel image, modules, and device tree blobs.
function setup_kernel() {
    cd "${d_kernel}"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2712_defconfig
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- config
    make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image modules dtbs
    mkdir -p "${d_rootfs}"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- INSTALL_MOD_PATH="${d_rootfs}" modules_install
}

# Setup basic binaries from Busybox.
function setup_busybox() {
    cd "${d_tools}/busybox"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- config
    make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CONFIG_PREFIX="${d_rootfs}" install
}

# Setup rootfs basic directory structure.
function setup_rootfs_dir_structure() {
    root_dirs=(dev proc sys etc root mnt tmp var/log run)
    for rdir in "${root_dirs[@]}"; do
        mkdir -p "${d_rootfs}/${rdir}"
    done
    chmod 1777 "${d_rootfs}/tmp"
}

# Setup the initial users and groups.
function setup_users_and_groups() {
    # Setup users.
    printf '%s\n' 'root:x:0:0:root:/root:/bin/sh' > "${d_rootfs}/etc/passwd"

    # Setup passwords.
    printf '%s\n' 'root::19000:0:99999:7:::' > "${d_rootfs}/etc/shadow"
    chmod 600 "${d_rootfs}/etc/shadow"

    # Setup groups.
    printf '%s\n' \
        'root:x:0:' \
        'daemon:x:1:' \
        'bin:x:2:' \
        'sys:x:3:' \
        'adm:x:4:' \
        'tty:x:5:' \
        'disk:x:6:' \
        'gpio:x:101:' \
        'i2c:x:102:' \
        'spi:x:103:' \
    > "${d_rootfs}/etc/group"
}

# Copy kernel image, device tree blobs, overlays, and setup boot config.
function prepare_bootfs() {
    mkdir -p "${d_boot}/overlays"
    cp "${d_kernel}/arch/arm64/boot/Image" "${d_boot}/kernel_2712.img"
    cp "${d_kernel}/arch/arm64/boot/dts/broadcom/bcm2712-rpi-5-b.dtb" "${d_boot}/"
    cp "${d_kernel}/arch/arm64/boot/dts/overlays/*.dtbo" "${d_boot}/overlays/"
    cp "${d_config}/config.txt.in" "${d_boot}/config.txt"
    cp "${d_config}/cmdline.txt.in" "${d_boot}/cmdline.txt"
}
