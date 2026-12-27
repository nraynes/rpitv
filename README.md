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


## License

Licensed under GPL-2.0.
