#!/bin/bash

function write() {
    local device="$1"
    if [[ -z "$device" ]]; then
        echo -e "Device is required to write image!"
        exit 1
    fi
    if [ ! -f "${raw_img}" ]; then
        echo -e "Create an image first before attempting to write to a device!"
        exit 1
    fi
    echo "This will overwrite EVERYTHING on device ${device}. Are you sure you want to continue?"
    select answer in yes no; do
        case "$answer" in
            yes) break ;;
            *) 
                echo "Not continuing."
                exit 0
                ;;
        esac
    done
    echo "Writing image at ${raw_img} to device ${device}..."
    sudo dd if="${raw_img}" of="${device}" bs=4M status=progress conv=fsync
}
