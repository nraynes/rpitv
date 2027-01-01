#!/bin/bash

# Setup Linux kernel image, modules, and device tree blobs.
function setup_kernel() {
    echo "Setting up kernel"
    cd "${d_kernel}"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2712_defconfig || throw "There was a problem defining the kernel configuration!"
    make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image modules dtbs || throw "There was a problem compiling the kernel!"
    mkdir -p "${d_rootfs}"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- INSTALL_MOD_PATH="${d_rootfs}" modules_install  || throw "There was a installing the kernel modules!"
}
