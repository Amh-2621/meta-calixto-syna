# Kernel paths inside Synaptics tree
DT_DIR = "${S}/arch/arm64/boot/dts/synaptics"
CFG_DIR = "${S}/arch/arm64/configs"

# Machine-specific search path
FILESEXTRAPATHS:prepend := "${THISDIR}/sl1680-optima-2gb:"

# Fetch our replacements
SRC_URI:append = " \
    file://sl1680-calixto-optima_2GB.dts \
    file://sl1680_default_defconfig \
"

# Overwrite vendor files before kernel configure
do_configure:append() {
# Replace vendor defconfig
    cp ${WORKDIR}/sl1680_default_defconfig ${CFG_DIR}/dolphin_defconfig
}

do_compile:prepend() {
    cp ${WORKDIR}/sl1680-calixto-optima_2GB.dts ${DT_DIR}/
}
