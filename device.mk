#
# SPDX-FileCopyrightText: Afnaan Shifau
# SPDX-License-Identifier: Apache-2.0
#

# A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# API levels
PRODUCT_SHIPPING_API_LEVEL := 35
BOARD_SHIPPING_API_LEVEL := 202404

# Boot animation
TARGET_SCREEN_HEIGHT := 2800
TARGET_SCREEN_WIDTH := 1260

# DebugFS
PRODUCT_SET_DEBUGFS_RESTRICTIONS := true

# Generic ramdisk
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# HIDL, some stock vendor HALs still use it
PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0-service \
    hwservicemanager

# Init, first stage needs the same fstab as the stock vendor image
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/fstab.default:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.default

# Kernel
PRODUCT_COPY_FILES += \
    device/nothing/Metroid-kernel/Image:kernel

# Overlays
PRODUCT_ENFORCE_RRO_TARGETS := *

# Audio, without it audioserver waits forever for the extension system_ext.prop enables
PRODUCT_PACKAGES += \
    libaudiohalvendorextn

PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/audio,$(TARGET_COPY_OUT_VENDOR)/etc/audio)

# Name and fingerprint of each region
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*.prop,$(LOCAL_PATH)/sku,$(TARGET_COPY_OUT_PRODUCT)/etc)

PRODUCT_PACKAGES += \
    FrameworksResMetroid \
    FrameworksResMetroidIND \
    SettingsResMetroid \
    SystemUIResMetroid \
    TelephonyResMetroid

# Garbage collector, same as stock
PRODUCT_ENABLE_UFFD_GC := true

# Partitions, super_empty.img gives fastboot a fresh layout
PRODUCT_BUILD_SUPER_PARTITION := true

# The kernel of stock, set METROID_KERNEL=halftone for our own
ifneq ($(METROID_KERNEL),halftone)
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := false
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := false
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := false
endif
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Qualcomm system services built from source
PRODUCT_PACKAGES += \
    libdisplayconfig.system.qti \
    qspa_default.rc \
    qspa_system.rc \
    vendor.display.config@2.0

# Recovery
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti.recovery \
    android.hardware.fastboot-service.example_recovery \
    android.hardware.health-service.example_recovery \
    fastbootd

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc

# Recovery, slot switching talks to UFS through the bsg interface
$(call soong_config_set,ufsbsg,ufsframework,bsg)

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Storage
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Telephony
PRODUCT_PACKAGES += \
    extphonelib \
    extphonelib-product \
    extphonelib.xml \
    extphonelib_product.xml \
    ims-ext-common \
    ims_ext_common.xml \
    qti-telephony-hidl-wrapper \
    qti-telephony-hidl-wrapper-prd \
    qti-telephony-utils \
    qti-telephony-utils-prd \
    qti_telephony_hidl_wrapper.xml \
    qti_telephony_hidl_wrapper_prd.xml \
    qti_telephony_utils.xml \
    qti_telephony_utils_prd.xml \
    telephony-ext

PRODUCT_BOOT_JARS += \
    telephony-ext

# Proprietary files, vendor and odm are the stock images
$(call inherit-product, vendor/nothing/Metroid/Metroid-vendor.mk)
