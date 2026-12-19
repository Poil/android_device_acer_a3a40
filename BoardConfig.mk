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

# Touchscreen: the Elan axes for the 1920x1200 landscape frame are the
# driver defaults. LK keeps only about the first 100 characters of the boot
# image command line, so parameters added here would never reach the kernel.

# Device tree (tags) at 0x4e000000 as in the stock Acer images, the layout the
# working recovery was tested with (the common tree puts it at 0x48000000)
BOARD_MKBOOTIMG_ARGS := $(subst --tags_offset $(BOARD_KERNEL_TAGS_OFFSET),--tags_offset 0x0df88000,$(BOARD_MKBOOTIMG_ARGS))
BOARD_KERNEL_TAGS_OFFSET := 0x0df88000
