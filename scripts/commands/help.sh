#!/bin/bash

function help() {
    printf '%s\n' \
        'Usage: ./do COMMAND' \
        '' \
        'COMMANDS:' \
        '   setup_host       Install build dependencies and setup host environment for development.' \
        '   clean            Remove the current staged trees and build directory to start fresh.' \
        '   stage            Build and create the staged trees for rootfs and bootfs.' \
        '   build            Build an image from the staged environmnent.' \
        '   write [DEVICE]   Write the created image to a storage device.' \
        '   help,-h,--help   Show usage information.'
    exit 0
}
