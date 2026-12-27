#!/bin/bash

scrdir="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
srcdir="$(dirname "${scrdir}")"

pkglist=()
while IFS=, read -r pkgname ver; do
    pkglist+=("${pkgname}>=${ver}")
done < "${srcdir}/config/alpine_bdm.csv"

sudo apk add "${pkglist[@]}"
