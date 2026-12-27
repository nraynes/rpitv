#!/bin/bash

scrdir="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
srcdir="$(dirname "${scrdir}")"

pkglist=()
while IFS=, read -r pkgname ver; do
    pkgentry="${pkgname}"
    if [ "$ver" != '' ]; then
        pkgentry+=" >= ${ver}"
    fi
    pkglist+=("$pkgentry")
done < "${srcdir}/config/rhel_bdm.csv"

sudo dnf install "${pkglist[@]}"
