$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_m.mk)

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi

# Common MT8163 tree (Fire HD 8 2016 base), with the board-specific files
# taken from this tree (see BoardConfig.mk: MT8163_* variables)
MT8163_NO_AMONET := true

# Audio policy with a 48 kHz-only capture profile; listed before the common
# tree so this copy wins over the common one
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml
$(call inherit-product, device/amazon/mt8163-common/mt8163.mk)

# Recovery (no amonet scripts)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.mt8163.rc:recovery/root/init.recovery.mt8163.rc

# Recovery init, recovery and adbd link against these, but nothing installed
# them in the recovery ramdisk: init then failed to link and the kernel panicked
PRODUCT_PACKAGES += \
    libcap.recovery \
    libcrypto_utils.recovery \
    libminijail.recovery \
    libpcre2.recovery \
    libpng.recovery \
    libtinyxml2.recovery

# The linker shims of the common tree (TARGET_LD_SHIM_LIBS) also apply in
# recovery: loading libc, liblog, libbase or libcutils pulls in its shim, and
# without them every recovery binary, init included, failed with
# "CANNOT LINK EXECUTABLE" (init exited with code 1, kernel panic)
PRODUCT_PACKAGES += \
    libshim_atomic.recovery \
    libshim_base.recovery \
    libshim_log.recovery \
    libshim_pthread.recovery

# Development builds: authorize a host for adb (path from the environment)
# and turn adb on from the first boot. Public builds leave both out: adb is
# off until the user enables it, and asks before trusting a computer.
ifneq ($(A3A40_ADB_KEYS),)
PRODUCT_ADB_KEYS := $(A3A40_ADB_KEYS)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.sys.usb.config=mtp,adb
endif

# Public builds: sign with private release keys (directory from the
# environment, holding releasekey, platform, shared, media and networkstack)
ifneq ($(A3A40_RELEASE_KEYS),)
PRODUCT_DEFAULT_DEV_CERTIFICATE := $(A3A40_RELEASE_KEYS)/releasekey
endif

# Screen: 1200x1920 panel, used in landscape by default
TARGET_SCREEN_WIDTH := 1200
TARGET_SCREEN_HEIGHT := 1920

# Touchscreen (Elan eKTH3260, input device "elan-touchscreen")
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/idc/elan-touchscreen.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/elan-touchscreen.idc

# Bluetooth address from the Acer nvram partition
PRODUCT_PACKAGES += \
    bt_addr_nvram.sh

# Optional Google apps (MindTheGapps, vendor/gapps, not part of this tree):
# build with WITH_GAPPS=true
ifeq ($(WITH_GAPPS),true)
$(call inherit-product-if-exists, vendor/gapps/arm64/arm64-vendor.mk)
endif
