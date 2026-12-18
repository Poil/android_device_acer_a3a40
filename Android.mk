LOCAL_PATH := $(call my-dir)

ifneq ($(filter a3a40,$(TARGET_DEVICE)),)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
