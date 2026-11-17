FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Static IP configuration for the XVE70 reference design
PACKAGECONFIG:append:xve70-module = " networkd resolved"

SRC_URI:append:xve70-module = " file://10-end0.network"

FILES:${PN}:append:xve70-module = " ${sysconfdir}/systemd/network"

do_install:append:xve70-module() {
    install -d ${D}${sysconfdir}/systemd/network
    install -m 0644 ${WORKDIR}/10-end0.network ${D}${sysconfdir}/systemd/network/
}
