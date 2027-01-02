#!/bin/bash

function build_iana_etc_from_scratch() {
    cd "${d_components}"
    wget https://sethwklein.net/iana-etc-2.30.tar.bz2
    tar -xf iana-etc-2.30.tar.bz2
    cd "${d_components}/iana-etc-2.30"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- test || throw "Tests for iana-etc-2.30 did not pass!"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- DESTDIR="${d_rootfs}" install
}

function setup_iana_etc() {
    copy_file "${d_config}/rootfs/etc/protocols" "${d_rootfs}/etc/"
    copy_file "${d_config}/rootfs/etc/services" "${d_rootfs}/etc/"
}
