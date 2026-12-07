#
# Copyright (C) 2024 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxxhdpi

# Tablet
TARGET_IS_TABLET := true
TARGET_IS_WIFI-ONLY := true

# Characteristics
PRODUCT_CHARACTERISTICS := tablet

# Boot animation
TARGET_SCREEN_HEIGHT := 1752
TARGET_SCREEN_WIDTH := 2800

# Set boot animation orientation and default display rotation to be landscape.
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.bootanim.set_orientation_logical_0=ORIENTATION_90

# Init
PRODUCT_PACKAGES += \
    init.gts9pwifi.rc

# Namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Overlay
DEVICE_PACKAGE_OVERLAYS += \
    $(LOCAL_PATH)/overlay \
    $(LOCAL_PATH)/overlay-lineage

# WiFi firmware symlinks
PRODUCT_PACKAGES += \
    firmware_wlanmdsp.otaupdate_symlink \
    firmware_wlan_mac.bin_symlink \
    firmware_WCNSS_qcom_cfg.ini_symlink

# Samsung IDC files
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/idc/,$(TARGET_COPY_OUT_VENDOR)/usr/idc)

# ANGLE
PRODUCT_PACKAGES += \
    ANGLE

# SamsungParts
PRODUCT_PACKAGES += \
   SPenActions \
   vendor.samsung.hardware.spen-service

# Touch
PRODUCT_PACKAGES += \
    vendor.lineage.touch-service.samsung

# Tablet core
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

# Display
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/display/displayconfig.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_id_4630946390972742531.xml

# FOD
$(call soong_config_set,samsungUdfpsVars,udfps_zorder,0x20000000u)
$(call soong_config_set,samsungUdfpsVars,dim_layer_zorder,0x20000001u)
$(call soong_config_set,qtidisplay,samsung_udfps,true)
$(call soong_config_set,surfaceflinger,udfps_lib,//hardware/samsung:libudfps_extension.samsung)
$(call soong_config_set,samsungTouchVars,enableGloveMode,true)
$(call soong_config_set,samsungTouchVars,enableHighTouchPollingRate,true)
$(call soong_config_set,samsungTouchVars,enableStylusMode,false)
# Inherit from the common OEM chipset makefile.
$(call inherit-product, device/samsung/sm8550-common/common.mk)

# Inherit from the proprietary files makefile.
$(call inherit-product, vendor/samsung/gts9pwifi/gts9pwifi-vendor.mk)
# DEBUG TEMPORAL (build de diagnóstico): adb activo desde el arranque y sin autorización,
# para sacar logcat del primer arranque. QUITAR antes de un build de uso diario.
PRODUCT_PRODUCT_PROPERTIES += \
    ro.adb.secure=0 \
    persist.sys.usb.config=mtp,adb

# DEBUG TEMPORAL: registro de arranque persistente en /cache (ver debug/x810-bootlog.sh).
# QUITAR antes de un build de uso diario.
PRODUCT_COPY_FILES += \
    device/samsung/gts9pwifi/debug/x810-bootlog.sh:$(TARGET_COPY_OUT_SYSTEM_EXT)/bin/x810-bootlog.sh \
    device/samsung/gts9pwifi/debug/x810-bootlog.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/x810-bootlog.rc
