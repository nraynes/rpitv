#!/bin/bash

function build() {
    if [ ! -d "${d_bootfs}" ] || [ ! -d "${d_rootfs}" ]; then
        throw "Stage an image before attempting to build one!"
    fi
    echo "Building image..."
    create_raw_image
    part_raw_image
    fmt_and_populate_image_partitions
}
