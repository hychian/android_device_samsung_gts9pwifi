#
# Copyright (C) 2023 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

# Inherit from gts9pwifi device
$(call inherit-product, device/samsung/gts9pwifi/device.mk)

# DEBUG TEMPORAL (build de diagnóstico): sin esto Lineage pone ro.debuggable=0 y
# ro.adb.secure=1 en userdebug, e init quita adb de persist.sys.usb.config.
# Tiene que ir antes de heredar common. QUITAR (junto con a54ce6e) antes de un build diario.
WITH_ADB_INSECURE := true

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

PRODUCT_DEVICE := gts9pwifi
PRODUCT_NAME := lineage_gts9pwifi
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-X810
PRODUCT_MANUFACTURER := samsung

## S Pen
TARGET_HAVE_SPEN := true

# GMS
WITH_GMS := true
WITH_GMS_COMMS_SUITE := false

PRODUCT_GMS_CLIENTID_BASE := android-samsung-ss

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="gts9pwifixx-user 16 BP4A.251205.006 X810XXS6EZI2 release-keys" \
    BuildFingerprint=samsung/gts9pwifixx/gts9pwifi:16/BP4A.251205.006/X810XXS6EZI2:user/release-keys \
    DeviceProduct=gts9pwifixx \
    SystemName=gts9pwifixx
