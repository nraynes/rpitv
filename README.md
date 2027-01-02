# Raspberry Pi TV

This is a custom linux image I'm building for the Raspberry Pi 5 to make it into a set top box with the absolute minimum necessary components.
I'm planning to build this from a custom linux base image from the official Raspberry Pi linux source tree, firmware, etc.
I'll be building KDE Plasma Bigscreen for the desktop environment, and include some default apps like OpenTubeX and Moonfin so it will 
just be ready to go after installation. Planning to make this into a .img file that can be flashed to an SD card using the official Raspberry Pi imager.

## Device Support

Right now, the only devices supported by this project are:
- Raspberry Pi 5
- Raspberry Pi Compute 5
- Raspberry Pi 500/500+

Support for other devices may be added in the future.
This project has only been tested on a Raspberry Pi 5 with 8GB of RAM, a heatsink, cooler, and case.
Though, it is likely this would work well on a 4GB model as well.

At this time, previous Raspberry Pi Models are not supported.

## Architecture

The architecture for this linux distribution:
**Kernel**: Raspberry Pi Linux Kernel v6.18
**Basic Binaries**: BusyBox Utilities v1.36
**Init System**: systemd v263
**C Library**: glibc v2.44
**User Interface**: KDE Plasma Bigscreen

## Planned Features

These are the features/apps that I plan to have in the finished product.
- Built on KDE Plasma Bigscreen (Wayland)
- Moonfin
    - Beautiful & Intuitive UI
    - Supports many different codecs
    - Supports hardware acceleration
    - Highly configurable interface
    - Interface has TV friendly design
    - Has decent controller support
    - Open-source
- OpenTubeX
    - Built on FreeTube, comes with all the benefits of FreeTube
    - More TV friendly interface
    - Kind-of OK controller support (will probably find workaround to make it better)
    - More reliable SABR player
    - Multiple platform support
    - Open-source

## Working List of Dependencies

This is a temporary list so I can track what dependencies will be needed to create a complete system.
These are specific to the functionality I want to include in the base system, and only extends to listing
top level dependencies for major components of the system.
- systemd
- busybox
- NetworkManager
- PipeWire
- SDDM
- plasma-bigscreen
    - All associated kde and base components.
- Moonfin
    - FFmpeg (w/ RPi specific patch)
    - mpv (libmpv specifically)
- OpenTubeX

## Building

A script called 'do' is in the root of the project.
This script is designed to perform all the steps automatically for building the system,
creating an image from it, and writing it to an sd card or usb storage device.

I highly recommend setting up a virtual machine to build this on, since messing something up
when building and installing system libraries can render a host system unusable, it'd be better
to screw up the virtual machine and be able to just create a new one in the event of a catastrophic
failure, rather than ruining your actual host machine.

## License

Licensed under GPL-2.0.
