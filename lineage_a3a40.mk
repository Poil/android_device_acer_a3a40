# Acer Iconia Tab 10 A3-A40 (MT8163, Wi-Fi only)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)
$(call inherit-product, device/acer/a3a40/device.mk)

PRODUCT_NAME := lineage_a3a40
PRODUCT_DEVICE := a3a40
PRODUCT_MANUFACTURER := Acer
PRODUCT_BRAND := Acer
PRODUCT_MODEL := A3-A40
PRODUCT_GMS_CLIENTID_BASE := android-acer
