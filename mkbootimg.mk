# Boot and recovery images with MediaTek KERNEL/ROOTFS (RECOVERY) headers (see tools/mtk_bootimg_hdr.py)
MTK_BOOTIMG_HDR := $(DEVICE_PATH)/tools/mtk_bootimg_hdr.py

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS) $(MTK_BOOTIMG_HDR)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@.aosp
	$(hide) python3 $(MTK_BOOTIMG_HDR) $@.aosp $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE))

# LK loads the ramdisk at 0x44000000 and the ram_console it shares with the
# kernel sits at 0x44400000, so a recovery ramdisk over 4 MiB gets overwritten
# and the recovery dies. Strip the symbol tables bionic keeps in linker64 and
# libc (about 200 KiB once compressed) and refuse a ramdisk that does not fit.
A3A40_RECOVERY_RAMDISK := $(PRODUCT_OUT)/ramdisk-recovery-a3a40.img
A3A40_RECOVERY_RAMDISK_MAX := 4128768
A3A40_STRIP := $(LLVM_PREBUILTS_PATH)/llvm-strip

$(A3A40_RECOVERY_RAMDISK): $(recovery_uncompressed_ramdisk) $(MKBOOTFS)
	@echo ----- Making stripped recovery ramdisk ------
	$(hide) rm -rf $@.root
	$(hide) cp -a $(TARGET_RECOVERY_ROOT_OUT) $@.root
	$(hide) find $@.root -type f | while read f; do \
		if [ "$$(head -c 4 "$$f" | od -An -c | tr -d ' ')" = "177ELF" ]; then \
			$(A3A40_STRIP) --strip-all "$$f"; fi; done
	$(hide) $(MKBOOTFS) -d $(TARGET_OUT) $@.root | $(LZMA) -9 -f -c > $@
	$(hide) rm -rf $@.root
	$(hide) size=$$(stat -c %s $@); if [ $$size -gt $(A3A40_RECOVERY_RAMDISK_MAX) ]; then \
		echo "recovery ramdisk is $$size bytes, over $(A3A40_RECOVERY_RAMDISK_MAX)"; exit 1; fi

$(INSTALLED_RECOVERYIMAGE_TARGET): INTERNAL_RECOVERYIMAGE_ARGS := $(subst $(recovery_ramdisk),$(A3A40_RECOVERY_RAMDISK),$(INTERNAL_RECOVERYIMAGE_ARGS))
$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(A3A40_RECOVERY_RAMDISK) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS) $(MTK_BOOTIMG_HDR)
	@echo ----- Making recovery image ------
	$(call build-recoveryimage-target, $@.aosp)
	$(hide) python3 $(MTK_BOOTIMG_HDR) $@.aosp $@ RECOVERY
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE))
