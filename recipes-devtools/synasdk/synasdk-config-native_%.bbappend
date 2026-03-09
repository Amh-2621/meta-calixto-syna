do_configure:append() {
    for cfg in \
        "${S}/configs/product/sl1680_poky_aarch64_rdk/sl1680_poky_aarch64_rdk_defconfig" \
        "${S}/configs/product/sl1680_spi_poky_aarch64_rdk/sl1680_spi_poky_aarch64_rdk_defconfig" \
        "${S}/configs/product/sl1680_usb_poky_aarch64_rdk/sl1680_usb_poky_aarch64_rdk_defconfig"
    do
        if [ -f "$cfg" ]; then
            bbnote "Patching defconfig at $cfg"

            sed -i 's|CONFIG_PREBOOT_MEMORY_SIZE="4GB"|CONFIG_PREBOOT_MEMORY_SIZE="2GB"|' "$cfg"
            sed -i 's|CONFIG_PREBOOT_MEMORY_VARIANT="default/default"|CONFIG_PREBOOT_MEMORY_VARIANT="ch0"|' "$cfg"
            sed -i 's|CONFIG_TZK_MEM_LAYOUT="stb_4g_cma_iommu"|CONFIG_TZK_MEM_LAYOUT="stb_2g_cma_iommu"|' "$cfg"
        else
            bbnote "Defconfig not found, skipping: $cfg"
        fi
    done
}
