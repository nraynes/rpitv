#!/bin/bash

# Functions to setup the host environment for development.
# Installs build dependencies for various operating systems.
# Sets up environment variables and pulls submodules.

function get_host() {
    if [ -f /etc/os-release ]; then
        os_release_id_param="$(grep -E ^ID= /etc/os-release)"
        os_release_id="${os_release_id_param#ID=}"
        printf '%s' "${os_release_id}"
    elif [ -f /usr/bin/pacman ]; then
        printf '%s' arch
    elif [ -f /usr/bin/apt ] || [ -f /usr/bin/dpkg ]; then
        printf '%s' debian
    elif [ -f /usr/bin/dnf ] || [ -f /usr/bin/rpm ] || [ -f /usr/bin/yum ]; then
        printf '%s' rhel
    else
        printf '%s' nodist
    fi
}

function setup_arch() {
    pkg_list=()
    while IFS=, read -r pkg_name pkg_ver; do
        pkg_list+=("${pkg_name}>=${pkg_ver}")
    done < "${d_config}/arch_bdm.csv"

    sudo pacman -Syu --needed "${pkg_list[@]}"
}

function setup_debian() {
    pkg_list=()
    while IFS=, read -r pkg_name pkg_ver; do
        pkg_list+=("${pkg_name} (>= ${pkg_ver})")
    done < "${d_config}/debian_bdm.csv"

    sudo apt-get satisfy "${pkg_list[@]}"
}

function setup_rhel() {
    pkg_list=()
    while IFS=, read -r pkg_name pkg_ver; do
        pkg_entry="${pkg_name}"
        if [ "$ver" != '' ]; then
            pkg_entry+=" >= ${pkg_ver}"
        fi
        pkg_list+=("$pkg_entry")
    done < "${d_config}/rhel_bdm.csv"

    sudo dnf install "${pkg_list[@]}"
}

function setup_nodist() {
    echo "No distribution setup is not supported yet..."
    exit 1
}

function setup_host() {
    case "$(get_host)" in
        arch|cachyos) setup_arch ;;
        debian|ubuntu) setup_debian ;;
        rhel|fedora) setup_rhel ;;
        *) setup_nodist ;;
    esac
}

function append_env_vars() {
    echo "Setting up environment variables"
    local path="$1"
    if [[ ! -v ARCH ]]; then
        printf '%s\n' 'export ARCH=arm64' >> "$path"
    fi
    if [[ ! -v CROSS_COMPILE ]]; then
        printf '%s\n' 'export CROSS_COMPILE=aarch64-linux-gnu-' >> "$path"
    fi
    if [[ ! -v INSTALL_MOD_PATH ]]; then
        printf '%s\n' "export INSTALL_MOD_PATH=${srcdir}/rootfs" >> "$path"
    fi
}

function setup_env() {
    if [ -f ~/.bashrc ]; then
        append_env_vars ~/.bashrc
    elif [ -f ~/.bash_profile ]; then
        append_env_vars ~/.bash_profile
    fi

    cd "${d_source}"
    echo "Fetching submodules"
    git submodule update --init --remote --recursive --depth=1
}
