#!/bin/bash

# Helper function.
function throw() {
    echo -e "ERROR: $1"
    exit 1
}
export -f throw

# Argument handling.
if [ "$#" -le 0 ]; then
    throw "A command is required!"
fi
command="$1"
shift

# Global variables.
cwd="$(pwd)"
d_source="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
d_scripts="${d_source}/scripts"
d_build="${d_source}/build"
d_image="${d_build}/image"
d_rootfs="${d_build}/rootfs"
d_bootfs="${d_build}/bootfs"
d_config="${d_source}/config"
d_tools="${d_source}/tools"
d_kernel="${d_source}/rpi-linux-kernel"

# Helper function.
function source_script() {
    local name="$1"
    local script_path="${d_scripts}/${name}"
    
    if [ -f "${script_path}" ]; then
        . "${script_path}"
    else
        throw "Script $name could not be found in $d_scripts."
    fi
}

# System root safety.
if [ "${d_source}" == '' ]; then
    throw "Source directory cannot be the system root '/'"
fi

# Source script functions.
source_script 'host_setup.sh'
source_script 'components/linux_kernel.sh'
source_script 'components/busybox.sh'
source_script 'staging.sh'
source_script 'image.sh'

# Command handler functions.
function configure_host() {
    echo "Configuring host..."
    setup_host
    setup_env
}

function clean_build() {
    echo "Cleaning build..."
    if [ -d "${d_build}" ]; then
        rm -rf "${d_build}"
    fi
}

function stage_image() {
    echo "Staging image..."
    setup_kernel
    setup_busybox
    setup_rootfs_dir_structure
    setup_users_and_groups
    prepare_bootfs
}

function build_image() {
    if [ ! -d "${d_bootfs}" ] || [ ! -d "${d_rootfs}" ]; then
        throw "Stage an image before attempting to build one!"
    fi
    echo "Building image..."
    create_raw_image
    part_raw_image
    fmt_and_populate_image_partitions
}

function show_usage() {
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

# Trap to handle exit cleanly.
function handle_exit() {
    cd "${cwd}"
}

trap handle_exit EXIT

# Main command handling logic.
function main() {
    case "$command" in
        setup_host) configure_host ;;
        clean) clean_build ;;
        stage) stage_image ;;
        build) build_image ;;
        write) write_img_to_sd_card "${@}" ;;
        help|-h|--help) show_usage ;;
        *) throw "$command is not a valid command!" ;;
    esac
    echo "Done!"
}

main "${@}" || exit $?
