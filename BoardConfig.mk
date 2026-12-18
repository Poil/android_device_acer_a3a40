DEVICE_PATH := device/acer/a3a40

-include device/amazon/mt8163-common/BoardConfigCommon.mk

TARGET_OTA_ASSERT_DEVICE := a3a40,A3-A40

# Kernel: Fire HD 8 (douglas) 3.18 kernel ported to the A3-A40
TARGET_KERNEL_SOURCE := kernel/acer/a3a40
TARGET_KERNEL_CONFIG := a3a40_defconfig

# Board-specific files used by the common tree instead of its own
MT8163_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt8163
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt8163

TARGET_SCREEN_DENSITY := 240

# Partitions (Acer GPT)
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 3758096384
BOARD_CACHEIMAGE_PARTITION_SIZE := 536870912
BOARD_USERDATAIMAGE_PARTITION_SIZE := 58031865856
BOARD_FLASH_BLOCK_SIZE := 131072

TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
BOARD_CUSTOM_BOOTIMG_MK := $(DEVICE_PATH)/mkbootimg.mk

# Touchscreen: LineageOS uses the panel in its 1920x1200 landscape frame
# (rotation 0), so the Elan axes are swapped and not inverted
BOARD_KERNEL_CMDLINE += elan_a3a40.swap_xy=1 elan_a3a40.invert_x=0 elan_a3a40.invert_y=0
