#!/bin/bash

# Setup basic binaries from Busybox.
function setup_busybox() {
    echo "Setting up busybox"
    cd "${d_components}/busybox"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig || throw "There was a problem defining the busybox configuration!"
    make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- || throw "There was a problem compiling busybox!"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CONFIG_PREFIX="${d_rootfs}" install  || throw "There was a problem installing the busybox files!"
}
