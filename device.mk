$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_m.mk)

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi

# Common MT8163 tree (Fire HD 8 2016 base), with the board-specific files
# taken from this tree (see BoardConfig.mk: MT8163_* variables)
$(call inherit-product, device/amazon/mt8163-common/mt8163.mk)

# Screen: 1200x1920 panel, used in landscape by default
TARGET_SCREEN_WIDTH := 1200
TARGET_SCREEN_HEIGHT := 1920

# Touchscreen (Elan eKTH3260, input device "elan-touchscreen")
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/idc/elan-touchscreen.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/elan-touchscreen.idc
