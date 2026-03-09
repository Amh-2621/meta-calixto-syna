
IMAGE_CMD:synausbimg () {

if [ "${MACHINE}" = "sl1680-optima-2gb-usb" ]; then
        cp "${DEPLOY_DIR_IMAGE}/gen3_ddr_phy_fw_0.bin.usb" "${DEPLOY_DIR_IMAGE}/${SYNAIMG_DEPLOY_SUBDIR}/"
        cp "${DEPLOY_DIR_IMAGE}/gen3_ddr_phy_fw_1.bin.usb" "${DEPLOY_DIR_IMAGE}/${SYNAIMG_DEPLOY_SUBDIR}/"
    fi
}
