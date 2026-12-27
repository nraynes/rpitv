#!/bin/bash

# Argument handling.
if [ "$#" -le 0 ]; then
    echo -e "A command is required!"
    exit 1
fi
command="$1"
shift

# Global variables.
cwd="$(pwd)"
d_source="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
d_scripts="${d_source}/scripts"
d_config="${d_source}/config"
d_rootfs="${d_source}/rootfs"
d_boot="${d_source}/boot"
d_tools="${d_source}/tools"
d_kernel="${d_source}/rpi-linux-kernel"

# System root safety.
if [ "${d_source}" == '' ]; then
    echo -e "Source directory cannot be the system root '/'"
    exit 1
fi

# Helper function.
function source_script() {
    local name="$1"
    local script_path="${d_scripts}/${name}"
    
    if [ -f "${script_path}" ]; then
        . "${script_path}"
    else
        echo -e "Script $name could not be found in $d_scripts."
        exit 1
    fi
}

# Source script functions.
source_script 'host_setup.sh'
source_script 'staging.sh'

# Command handler functions.
function configure_host() {
    setup_host
    setup_env
}

function clean_build() {
    if [ -d "${d_rootfs}" ]; then
        rm -rf "${d_rootfs}"
    fi
    if [ -d "${d_boot}" ]; then
        rm -rf "${d_boot}"
    fi
}

function stage_image() {
    setup_kernel
    setup_busybox
    setup_rootfs_dir_structure
    setup_users_and_groups
    prepare_bootfs
}

function show_usage() {
    printf '%s\n' \
        'Usage: ./do [COMMAND]' \
        '' \
        'COMMANDS:' \
        '   setup_host       Install build dependencies and setup host environment for development.' \
        '   clean            Remove the current staged trees and build directory to start fresh.' \
        '   stage            Build and create the staged trees for rootfs and bootfs.' \
        '   help,-h,--help   Show usage information.'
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
        help|-h|--help) show_usage ;;
        *) 
            echo -e "$command is not a valid command!"
            exit 1
            ;;
    esac
}

main || exit $?
