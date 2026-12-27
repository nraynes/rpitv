#!/bin/bash

scrdir="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
srcdir="$(dirname "${scrdir}")"

pkglist=()
while IFS=, read -r pkgname ver; do
    pkglist+=("${pkgname}>=${ver}")
done < "${srcdir}/config/arch_bdm.csv"

sudo pacman -Syu --needed "${pkglist[@]}"
