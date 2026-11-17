# Enclustra: load the PL (pld.pdi) from the partition the boot script was found on
if load ${devtype} ${devnum}:${distro_bootpart} ${kernel_comp_addr_r} pld.pdi; then
	fpga load 0 ${kernel_comp_addr_r} ${filesize}
fi
