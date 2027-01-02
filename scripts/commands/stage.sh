#!/bin/bash

function stage() {
    echo "Staging image..."
    setup_kernel
    setup_busybox
    setup_rootfs_dir_structure
    setup_users_and_groups
    prepare_bootfs
    setup_all_components
}
