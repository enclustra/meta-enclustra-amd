FILESEXTRAPATHS:prepend := "${THISDIR}/files/common:"

FILESEXTRAPATHS:prepend:zynqmp-generic := "${THISDIR}/files/zynqmp:"
FILESEXTRAPATHS:prepend:zynq-generic := "${THISDIR}/files/zynq:"
FILESEXTRAPATHS:prepend:xve70-module := "${THISDIR}/files/versal:"

ENCLUSTRA_BOOTMODE := "sd"
ENCLUSTRA_BOOTMODE:enclustra-qspi := "qspi"
ENCLUSTRA_BOOTMODE:enclustra-emmc := "emmc"

FILESEXTRAPATHS:prepend:zynqmp-generic := "${THISDIR}/files/zynqmp/${ENCLUSTRA_BOOTMODE}:"
FILESEXTRAPATHS:prepend:zynq-generic := "${THISDIR}/files/zynq/${ENCLUSTRA_BOOTMODE}:"
FILESEXTRAPATHS:prepend:xve70-module := "${THISDIR}/files/versal/${ENCLUSTRA_BOOTMODE}:"

## common (Zynq/ZynqMP only, not applicable to Versal)
ENCLUSTRA_COMMON_UBOOT_SRC = " \
	file://0008-Enclustra-MAC-address-readout-from-EEPROM.patch \
	file://0012-Atsha204a-upstream-fixes.patch \
	file://0050-update-ksz9131-driver.patch \
	file://u-boot.cfg \
"
SRC_URI:append:zynqmp-generic = "${ENCLUSTRA_COMMON_UBOOT_SRC}"
SRC_URI:append:zynq-generic = "${ENCLUSTRA_COMMON_UBOOT_SRC}"

## specific
# Versal: EEPROM MAC support (M24128)
SRC_URI:append:xve70-module = " \
	file://u-boot.cfg \
	file://20260929_0001_enclustra-board-add-M24128-EEPROM-MAC-support-26.1.patch \
"
SRC_URI:append:zynqmp-generic = " file://0010-Enclustra-Zynqmp-Board-Patch.patch"
SRC_URI:append:zynqmp-generic = " file://sf_default_speed_50mhz.cfg"
SRC_URI:remove:xu61-module = " file://sf_default_speed_50mhz.cfg"
SRC_URI:append:xu61-module = " file://sf_default_speed_40mhz.cfg"
SRC_URI:append:zynq-generic = " file://0010-Enclustra-Zynq-Board-Patch.patch"
SRC_URI:append:zynq-generic = " file://sf_default_speed_50mhz.cfg"
SRC_URI:append:zx1-module = " file://u-boot-nand.cfg"
SRC_URI:append:zx3-module = " file://u-boot-nand.cfg"
SRC_URI:append:zx5-module = " file://u-boot-nand.cfg"
SRC_URI:append:enclustra-qspi:qspi-64-mbytes = " file://qspi-64-mbytes.cfg"
SRC_URI:append:enclustra-qspi:qspi-128-mbytes = " file://qspi-128-mbytes.cfg"
