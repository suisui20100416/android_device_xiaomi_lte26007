#
# Copyright (C) 2026 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from lte26007 device
$(call inherit-product, device/xiaomi/lte26007/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_DEVICE := lte26007
PRODUCT_NAME := lineage_lte26007
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := HM 2A
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

# Android 10 老设备兼容
PRODUCT_SHIPPING_API_LEVEL := 19

# 基带：保留 AOSP Q HIDL rild（/system/vendor/bin/hw/rild）与 libril（/system/lib），
# 通过 BOARD_PROVIDES_LIBRIL 分支的 Android.mk 安装到不与 vendor 冲突的路径；
# 运行时由 Q rild 加载联芯 vendor libreference-ril.so。
