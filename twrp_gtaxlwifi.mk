# SPDX-FileCopyrightText: 2026 ElDavoo
# SPDX-License-Identifier: Apache-2.0

DEVICE_PATH := device/samsung/gtaxlwifi

$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := gtaxlwifi
PRODUCT_NAME := twrp_gtaxlwifi
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-T580
PRODUCT_MANUFACTURER := Samsung
PRODUCT_PLATFORM := exynos7870

PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_PACKAGES += fastbootd libsqlite android.hardware.health-service.gtaxl_recovery
PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# adbd starts at boot
PRODUCT_ODM_PROPERTIES += ro.debuggable=1
PRODUCT_PRODUCT_PROPERTIES += ro.debuggable=1
PRODUCT_SYSTEM_EXT_PROPERTIES += ro.debuggable=1

PRODUCT_SYSTEM_PROPERTIES += \
    ro.crypto.allow_encrypt_override=true \
    ro.minui.pixel_format=RGBX_8888
