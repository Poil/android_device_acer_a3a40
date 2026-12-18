# Boot and recovery images with MediaTek KERNEL/ROOTFS (RECOVERY) headers (see tools/mtk_bootimg_hdr.py)
MTK_BOOTIMG_HDR := $(DEVICE_PATH)/tools/mtk_bootimg_hdr.py

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS) $(MTK_BOOTIMG_HDR)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@.aosp
	$(hide) python3 $(MTK_BOOTIMG_HDR) $@.aosp $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE))

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS) $(MTK_BOOTIMG_HDR)
	@echo ----- Making recovery image ------
	$(call build-recoveryimage-target, $@.aosp)
	$(hide) python3 $(MTK_BOOTIMG_HDR) $@.aosp $@ RECOVERY
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE))
