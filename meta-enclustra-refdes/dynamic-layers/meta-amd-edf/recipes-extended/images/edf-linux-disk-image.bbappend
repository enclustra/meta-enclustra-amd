# Extra packages for the Enclustra XVE70 reference designs on top of the EDF disk image
# (libdrm, libdrm-tests, i2c-tools, pciutils, iperf3, ... are already part of the EDF image)
IMAGE_INSTALL:append:xve70-module = " \
    fio \
    hdparm \
    kmscube \
    nvme-cli \
"

# Allow root login without a password (development image)
EXTRA_IMAGE_FEATURES:append:xve70-module = " debug-tweaks"
