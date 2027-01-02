#!/bin/bash

function setup_glibc() {
    local d_glibc="${d_components}/glibc"
    mkdir "${d_glibc}/build"
    cd "${d_glibc}/build"
    "${d_glibc}/configure" --prefix=/usr \
        --disable-werror \
        --disable-nscd \
        libc_cv_slibdir=/usr/lib \
        --enable-stack-protector=strong \
        --enable-kernel=6.18
}
