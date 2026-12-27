#!/bin/bash

scrdir="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
host_os="$("${scrdir}/get_host.sh")"
case "${host_os}" in 
    arch|cachyos) "${scrdir}/setup_arch.sh" ;;
    debian|ubuntu) "${scrdir}/setup_debian.sh" ;;
    rhel|fedora) "${scrdir}/setup_rhel.sh" ;;
    alpine) "${scrdir}/setup_alpine.sh" ;;
    nodist) "${scrdir}/setup_nodist.sh" ;;
esac
