FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Segmented configuration (XVE70): the PL (pld.pdi) is loaded by U-Boot from the
# boot partition before the kernel is loaded.
SRC_URI:append:xve70-module = " file://enclustra-pld-load.cmd"

do_compile:prepend:xve70-module() {
    if ! grep -q "Enclustra: load the PL" ${WORKDIR}/edf-linux-boot.cmd; then
        sed -i '/^setenv kernel_bootcmd/r ${WORKDIR}/enclustra-pld-load.cmd' ${WORKDIR}/edf-linux-boot.cmd
    fi
}
