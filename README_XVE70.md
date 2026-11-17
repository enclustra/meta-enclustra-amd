# Enclustra Linux Reference Design for Andromeda XVE70 (AMD Versal AI Edge Gen 2)

## Description

The reference design is based on [AMD Embedded Development Framework (EDF)](https://github.com/Xilinx/edf) release 2026.1, which uses the following versions:

- Yocto: scarthgap
- U-Boot: 2026.01
- Linux kernel: 6.18.10

Supported products:

* [Enclustra Andromeda XVE70 product series](https://www.enclustra.com/en/products/system-on-chip-modules/amd-versal-xve-70-ai/)

Supported machine targets:

- refdes-xve70-pe5

Supported boot modes:

- enclustra-sd

> **_NOTE:_** **Only booting from SD card is supported for now.**

## Host Requirements

Refer to the official yocto documentation for the [build host preparation](https://docs.yoctoproject.org/singleindex.html#preparing-the-build-host) and the [system requirements](https://docs.yoctoproject.org/scarthgap/ref-manual/system-requirements.html#system-requirements).

Additional required packages:

1. The [repo tool](https://gerrit.googlesource.com/git-repo/) is used to gather all required meta layers and repositories. Follow the [install instructions](https://gerrit.googlesource.com/git-repo/#install) to install it.

2. The `bmaptool` utility is used to write the image to the SD card:
```bash
sudo apt-get install bmap-tools
```

3. The AMD Vivado/Vitis tools (2026.1) are needed to generate the system device tree (`sdtgen`) from the XSA.

## Build

### Project Setup

1. Use the repo tool to setup all required layers and repositories using the [AMD yocto manifests repository](https://github.com/Xilinx/yocto-manifests/) in your workspace. The EDF uses the `default-edf.xml` manifest:

```bash
repo init -u "https://github.com/Xilinx/yocto-manifests.git" -b "rel-v2026.1" -m default-edf.xml
repo sync
```

2. Clone this repository in the same workspace:
```bash
git clone <url-of-this-repository> meta-enclustra-configs
```

The expected workspace folder structure is given below (only the relevant folders are listed):
```bash
├── edf-init-build-env
├── meta-enclustra-configs
│   ├── LICENSE
│   ├── meta-enclustra-baseboard
│   ├── meta-enclustra-module
│   ├── meta-enclustra-refdes
│   ├── README.md
│   └── README_XVE70.md
├── sources
│   ├── meta-amd-edf
│   ├── meta-amd-adaptive-socs
│   ├── meta-xilinx
│   ├── poky
│   └── ...
└── xve70-hw
    ├── Andromeda_XVE70_PE5.xsa
    └── sdt
```

3. Source the `edf-init-build-env` script to setup the yocto project build folder and build environment:
```bash
source ./edf-init-build-env build
```
This will create the build folder and change into the `build` folder in your workspace.

4. Add the Enclustra meta layers:
```bash
bitbake-layers add-layer ../meta-enclustra-configs/meta-enclustra-module
bitbake-layers add-layer ../meta-enclustra-configs/meta-enclustra-baseboard
bitbake-layers add-layer ../meta-enclustra-configs/meta-enclustra-refdes
```
The layers should be added to `conf/bblayers.conf`:
```bash
tail conf/bblayers.conf
    /ws/sources/poky/../meta-embedded-plus \
    /ws/meta-enclustra-configs/meta-enclustra-module \
    /ws/meta-enclustra-configs/meta-enclustra-baseboard \
    /ws/meta-enclustra-configs/meta-enclustra-refdes \
    "
```

5. Generate the system device tree (SDT) from the XSA exported from Vivado. The XSA can be obtained from the respective reference design repository, or exported from your own Vivado project (**File -> Export -> Export Hardware**, including the bitstream/device image).

```bash
sdtgen -xsa <path-to-xsa> -dir <sdt-output-dir>
```

Example:
```bash
sdtgen -xsa /ws/xve70-hw/Andromeda_XVE70_PE5.xsa -dir /ws/xve70-hw/sdt
```

> **_NOTE:_** **Source the Vivado/Vitis `settings64.sh` first to make `sdtgen` available.**

6. The reference design relies on the `gen-machineconf` tool provided by the [meta-xilinx repository](https://github.com/Xilinx/meta-xilinx) to generate the machine config. Unlike the Zynq and Zynq MPSoC devices (`parse-xsa`), the Versal Gen 2 devices use the SDT flow (`parse-sdt`).

This tool takes the SDT and the boot PDI exported from Vivado as input and generates a machine config that can be used in the yocto project as the target **MACHINE**.

The following parameters are needed to create the machine config for the reference design:
```bash
gen-machineconf parse-sdt \
    --hw-description <path-to-sdt-dir> \
    --machine-name <machine-name> \
    --require-machine <refdes-machine-conf> \
    --machine-overrides enclustra-sd \
    -p <path-to-boot-pdi> \
    -D
```

Example:
```bash
gen-machineconf parse-sdt \
    --hw-description /ws/xve70-hw/sdt/ \
    --machine-name xve70-pe5-sdt \
    --require-machine refdes-xve70-pe5 \
    --machine-overrides enclustra-sd \
    -p /ws/xve70-hw/sdt/Andromeda_XVE70_PE5_boot.pdi \
    -D
```

> **_NOTE:_** **The following warning can be ignored**:
`[WARNING] A machine refdes-xve70-pe5 was found in /ws/meta-enclustra-configs/meta-enclustra-baseboard/conf/machine/refdes-xve70-pe5.conf, this may conflict with the machine you specified.  It is recommended to use a different name for your machine.`

The `gen-machineconf` command sets the newly generated **MACHINE** in `conf/local.conf`:
```bash
tail conf/local.conf
MACHINE = "xve70-pe5-sdt"
```

7. Build the image:
```bash
bitbake edf-linux-disk-image
```

> **_NOTE:_** **The same `edf-linux-disk-image` is used for all Versal Gen 2 builds. The Enclustra layers add the XVE70 specific packages, the device tree files and the U-Boot script that loads the PL configuration (`pld.pdi`).**

### Accelerate Build

To reuse the downloaded files and built packages for further builds, the **DL_DIR** and **SSTATE_DIR** variables can be set to a local directory. If this project is built for the first time, these directories must be created manually before the build is started. If the variables are not set, the default directories in the build directory are used.

For example:

```bash
export SSTATE_DIR="${HOME}/yocto-cache/aarch64-scarthgap/sstate-cache"
export DL_DIR="${HOME}/yocto-cache/aarch64-scarthgap/downloads"
export BB_ENV_PASSTHROUGH_ADDITIONS="DL_DIR SSTATE_DIR"
```

## Deployment

The OpenEmbedded Image Creator (wic) creates a partitioned image file for the SD card. The image file to be deployed on the SD card can be found in the `build/tmp/deploy/images/xve70-pe5-sdt` directory, e.g. **edf-linux-disk-image-xve70-pe5-sdt.rootfs.wic**.

The SD card has three partitions:

1. Boot partition (`boot.bin`, `boot.scr`, `pld.pdi`)
2. Root file system partition
3. Additional storage partition

### Creating a Bootable SD Card

Copy the image file to an SD card, e.g.

```bash
sudo bmaptool copy edf-linux-disk-image-xve70-pe5-sdt.rootfs.wic <device>
```

or alternatively:

```bash
sudo dd if=edf-linux-disk-image-xve70-pe5-sdt.rootfs.wic of=<device> bs=4M && sync
```

Note that the device of the SD card (\<device\>) needs to be replaced with the SD card device on your host (e.g. /dev/sdd). Double check the device name, all data on it will be overwritten.

Boot from the SD card as described in the respective reference design documentation (Section **"Booting from the SD Card"**).

### Login

The root user can log in without a password.