# Segmented configuration: boot.bin only contains the boot PDI, the PL part
# (pld.pdi) is loaded by U-Boot (fpga load). Make it available in the deploy
# directory so that it can be added to the boot partition (IMAGE_BOOT_FILES).
do_deploy:append:xve70-module() {
    pld_pdi=$(ls ${DEPLOYDIR}/system-dt${IMAGE_VERSION_SUFFIX}/*_pld.pdi 2>/dev/null | head -n 1)
    if [ -z "${pld_pdi}" ]; then
        bbfatal "No *_pld.pdi found in the SDT (SDT_URI) - cannot create pld.pdi"
    fi
    install -m 0644 "${pld_pdi}" ${DEPLOYDIR}/pld.pdi
}
