#!/bin/bash

function clean() {
    echo "Cleaning build..."
    if [ -d "${d_build}" ]; then
        rm -rf "${d_build}"
    fi
}
