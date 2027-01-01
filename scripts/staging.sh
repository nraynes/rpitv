#!/bin/bash

# Functions to setup the root filesystem partition staging tree.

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
    [ ! -f "${d_config}/bootfs/config.txt.in" ] && throw "${d_config}/bootfs/config.txt.in file not found!"
    [ ! -f "${d_config}/bootfs/cmdline.txt.in" ] && throw "${d_config}/bootfs/cmdline.txt.in file not found!"

    cp "${d_kernel}/arch/arm64/boot/Image" "${d_bootfs}/kernel_2712.img"
    cp "${d_kernel}/arch/arm64/boot/dts/broadcom/bcm2712-rpi-5-b.dtb" "${d_bootfs}/"
    cp "${d_kernel}/arch/arm64/boot/dts/overlays"/*.dtbo "${d_bootfs}/overlays/"
    cp "${d_config}/bootfs/config.txt.in" "${d_bootfs}/config.txt"
    cp "${d_config}/bootfs/cmdline.txt.in" "${d_bootfs}/cmdline.txt"
}
