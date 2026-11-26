# Copyright (C) 2026 The CyanogenMod Project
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

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from lte26007 device
$(call inherit-product, device/xiaomi/lte26007/device.mk)

# Inherit some common CM stuff.
$(call inherit-product, vendor/cm/config/common_full_phone.mk)

# Device identifier. This must come after all inclusions
PRODUCT_DEVICE := lte26007
PRODUCT_NAME := cm_lte26007
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := HM 2A
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    TARGET_DEVICE=lte26007 \
    BUILD_FINGERPRINT=Xiaomi/full_lte26007/lte26007:4.4.4/KTU84Q/V9.2.3.0.KHLCNEK:user/release-keys \
    PRIVATE_BUILD_DESC="full_lte26007-user 4.4.4 KTU84Q V9.2.3.0.KHLCNEK release-keys"
