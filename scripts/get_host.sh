#!/bin/bash

# Get the current host os id. If /etc/os-release does not exists,
# the package manager present will be used to determine the running environment.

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
elif [ -f /usr/bin/apk ]; then
    printf '%s' alpine
else
    printf '%s' nodist
fi
