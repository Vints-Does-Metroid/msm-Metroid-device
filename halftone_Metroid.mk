#
# SPDX-FileCopyrightText: Afnaan Shifau
# SPDX-License-Identifier: Apache-2.0
#
# ROM specific part, everything else in this tree is ROM neutral.

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

$(call inherit-product, device/nothing/Metroid/device.mk)

$(call inherit-product, vendor/halftone/config/common.mk)

# Glyph Matrix
PRODUCT_PACKAGES += HalftoneGlyph

PRODUCT_NAME := halftone_Metroid
PRODUCT_DEVICE := Metroid
PRODUCT_MANUFACTURER := Nothing
PRODUCT_BRAND := Nothing
PRODUCT_MODEL := A024

PRODUCT_GMS_CLIENTID_BASE := android-nothing

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="qssi_64-user 17 CQ2A.260522.002-CP2A.260605.016 2611271550 release-keys" \
    BuildFingerprint=Nothing/Metroid/Metroid:17/CQ2A.260522.002-CP2A.260605.016/2611271550:user/release-keys \
    DeviceName=Metroid \
    DeviceProduct=Metroid \
    SystemDevice=Metroid \
    SystemName=Metroid
