FILESEXTRAPATHS:prepend := "${THISDIR}/sl1680-optima-2gb:"

DT_DIR = "${S}/boot/u-boot_2019_10/arch/arm/dts"

SRC_URI:append = " \
    file://sl1680-calixto-optima_2GB.dts \
"

do_configure:append() {
    cp ${WORKDIR}/sl1680-calixto-optima_2GB.dts ${DT_DIR}/dolphin-rdk.dts
}


do_compile () {
    security_tools_path="${STAGING_DIR_NATIVE}${prefix}/libexec/syna/"
    security_keys_path="${STAGING_DATADIR_NATIVE}/syna/keys/${syna_chip_name}/${syna_chip_rev}"

    if [ "null${SYNA_SDK_REVISION}" != "null" ]; then
        export LOCALVERSION=".${SYNA_SDK_REVISION}"
    fi
    clean=0 . build/module/uboot/build.sh "${CONFIG_FILE}"

    if [ $? -ne 0 ]; then
        echo 'bootloader build failed!'
        exit 1
    fi
}

do_deploy () {
    # bootloader.subimg
    prepend_image_info.sh "${B}/target/release/uboot/uboot_en.bin" "${DEPLOYDIR}/bootloader_nopreload.subimg"

    if [ "${MACHINE}" != "sl1680-optima-2gb-usb" ]; then
        if [ -f "${B}/target/release/uboot/sm_fw_en.bin" ]; then
            install -m 0644 "${B}/target/release/uboot/sm_fw_en.bin" "${DEPLOYDIR}"
        fi
        exec_cmd="parse_pt_emmc 101 101 \
                  ${CONFIG_EMMC_BLOCK_SIZE} ${CONFIG_EMMC_TOTAL_SIZE}"
        if [ "${MACHINE}" = "sl1680-optima-2gb-spi" ]; then
            . "${STAGING_DIR_NATIVE}/usr/share/syna/build/${SYNA_SDK_FLASH_TYPE_CFG_FILE}"
            exec_cmd="parse_pt 0 0 \
                      ${spi_block_size} ${spi_total_size}"
        fi

        exec_args="${EMMC_PT_FILE} \
                  ${DEPLOYDIR}/linux_params_mtdparts \
                  ${DEPLOYDIR}/version_table \
                  ${DEPLOYDIR}/subimglayout "
        if [ "${MACHINE}" != "sl1680-optima-2gb-spi" ]; then
            exec_args="${exec_args} \
                                  ${DEPLOYDIR}/emmc_part_table \
                                  ${DEPLOYDIR}/emmc_part_list \
                                  ${DEPLOYDIR}/emmc_image_list "
        fi

        # Parse pt file
        ${exec_cmd} ${exec_args}

        # Update the CRC of the version table
        crc -a "${DEPLOYDIR}/version_table"
        if [ "${MACHINE}" != "sl1680-optima-2gb-spi" ]; then
            # Change the subimage files to .gz
            sed -i -e 's:\([a-zA-Z0-9]\+\)\(_[a|b]\)\?\.subimg,:\1.subimg.gz,:' "${DEPLOYDIR}/emmc_image_list"
        fi
    else
        python3 "${WORKDIR}/generate_boot_manifest.py" \
            --uboot_binary "${B}/target/release/uboot/uboot_en.bin" \
            --sdk_config "${STAGING_DATADIR_NATIVE}/syna/build/.config" \
            --uboot_config "${B}/target/release/uboot/intermediate/output_uboot/.config" \
            --output "${WORKDIR}/manifest.yaml"
        install -m 0644 "${WORKDIR}/manifest.yaml" "${DEPLOYDIR}/manifest.yaml"
    fi
}

