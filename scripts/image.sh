#!/bin/bash

# Functions to create an image from the staged environment.

function create_raw_image() {
    echo "Creating raw image"
    if [ -f "${raw_img}" ]; then
        rm "${raw_img}"
    fi
    mkdir -p "${d_image}"
    dd if=/dev/zero of="${raw_img}" bs=1M count=1024
}

function part_raw_image() {
    echo "Partitioning image"
    parted -s "${raw_img}" mklabel msdos
    parted -s "${raw_img}" mkpart primary fat32 1MiB 129MiB
    parted -s "${raw_img}" set 1 boot on
    parted -s "${raw_img}" mkpart primary ext4 129MiB 100%
}

function unmount_img() {
    mountpoint -q "${bfsmnt}" && sudo umount "${bfsmnt}"
    mountpoint -q "${rfsmnt}" && sudo umount "${rfsmnt}"
    [ "$LOOP_DEV" != '' ] && sudo losetup -d "${LOOP_DEV}"
}

function fmt_and_populate_image_partitions() {
    echo "Formatting and populating image"
    LOOP_DEV=$(sudo losetup -fP --show "${raw_img}")
    sudo mkfs.vfat -F 32 -n "bootfs" "${LOOP_DEV}p1"
    sudo mkfs.ext4 -F -L "rootfs" "${LOOP_DEV}p2"
    sudo mkdir -p "${bfsmnt}" "${rfsmnt}"
    sudo mount "${LOOP_DEV}p1" "${bfsmnt}"
    sudo mount "${LOOP_DEV}p2" "${rfsmnt}"
    sudo cp -r "${d_bootfs}"/* "${bfsmnt}"
    sudo cp -a "${d_rootfs}"/* "${rfsmnt}"
    sync
    unmount_img
}

function configure_image() {
    fmt_and_populate_image_partitions || unmount_img
}
