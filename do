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
d_tools="${d_source}/tools"
d_image="${d_build}/image"
d_rootfs="${d_build}/rootfs"
d_bootfs="${d_build}/bootfs"
d_config="${d_source}/config"
d_components="${d_source}/components"
d_kernel="${d_source}/rpi-linux-kernel"
raw_img="${d_image}/base.img"
bfsmnt="/mnt/rpi/staged/bootfs"
rfsmnt="/mnt/rpi/staged/rootfs"
LOOP_DEV=''

# Helper functions.
function import() {
    for name in "${@}"; do
        if [ -f "${d_scripts}/${name}" ]; then
            . "${d_scripts}/${name}"
        else
            throw "Script $name could not be found in $d_scripts."
        fi
    done
}

function copy_file() {
    local src="$1"
    local dst="$2" # Must be directory.
    local new_name="$3"
    [ "${src}" == '' ] && throw "No source file provided for copy!"
    [ "${dst}" == '' ] && throw "No destination provided for copy!"
    [ "${dst}" == '/' ] && throw "Destination for copy cannot be host system root!"
    [ ! -f "${src}" ] && throw "${src} file not found!"
    [ ! -d "${dst}" ] && mkdir -p "${dst}"
    [ "${new_name}" != '' ] && dst="${dst%/}/${new_name}"
    cp "${src}" "${dst}"
}

function copy_dir() {
    local src="$1" # Must be directory.
    local dst="$2" # Must be directory.
    [ "${src}" == '' ] && throw "No source file provided for copy!"
    [ "${dst}" == '' ] && throw "No destination provided for copy!"
    [ "${dst}" == '/' ] && throw "Destination for copy cannot be host system root!"
    [ ! -d "${src}" ] && throw "${src} directory not found!"
    [ ! -d "${dst}" ] && mkdir -p "${dst}"
    cp -r "${src}" "${dst}"
}

function copy_glob() {
    local src="$1" # Must be directory.
    local glob=$2
    local dst="$3" # Must be directory.
    [ "${src}" == '' ] && throw "No source file provided for copy!"
    [ "${dst}" == '' ] && throw "No destination provided for copy!"
    [ "${dst}" == '/' ] && throw "Destination for copy cannot be host system root!"
    [ ! -d "${src}" ] && throw "${src} directory not found!"
    [ ! -d "${dst}" ] && mkdir -p "${dst}"
    cp "${src}"${glob} "${dst}"
}

# System root safety.
if [ "${d_source}" == '' ]; then
    throw "Source directory cannot be the system root '/'"
fi

# Source script functions.
import 'host_setup.sh' \
    'components/linux_kernel.sh' \
    'components/busybox.sh' \
    'components/iana-etc.sh' \
    'build_components.sh' \
    'staging.sh' \
    'image.sh' \
    'commands/setup_host.sh' \
    'commands/clean.sh' \
    'commands/stage.sh' \
    'commands/build.sh' \
    'commands/write.sh' \
    'commands/help.sh'

# Trap to handle exit cleanly.
function handle_exit() {
    cd "${cwd}"
}

trap handle_exit EXIT

# Main command handling logic.
function main() {
    case "$command" in
        setup_host) setup_host ;;
        clean) clean ;;
        stage) stage ;;
        build) build ;;
        write) write "${@}" ;;
        help|-h|--help) help ;;
        *) throw "$command is not a valid command!" ;;
    esac
    echo "Done!"
}

main "${@}" || exit $?
