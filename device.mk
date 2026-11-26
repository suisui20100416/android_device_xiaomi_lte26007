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

LOCAL_PATH := device/xiaomi/lte26007

# 内核
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/fstab.leadcoreinnopower:root/fstab.leadcoreinnopower \
    $(LOCAL_PATH)/rootdir/init.leadcoreinnopower.rc:root/init.leadcoreinnopower.rc \
    $(LOCAL_PATH)/rootdir/init.target.rc:root/init.target.rc \
    $(LOCAL_PATH)/rootdir/init.lc1860.3connective.rc:root/init.lc1860.3connective.rc \
    $(LOCAL_PATH)/rootdir/init.lc1860.usb.rc:root/init.lc1860.usb.rc \
    $(LOCAL_PATH)/rootdir/ueventd.leadcoreinnopower.rc:root/ueventd.leadcoreinnopower.rc \
    $(LOCAL_PATH)/rootdir/set-serial.sh:system/bin/set-serial.sh \
    $(LOCAL_PATH)/rootdir/etc/setup_wifi_nvram.sh:system/etc/setup_wifi_nvram.sh

# 输入设备
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/comip-gpio-keys.kl:system/usr/keylayout/comip-gpio-keys.kl \
    $(LOCAL_PATH)/keylayout/comip-keypad.kl:system/usr/keylayout/comip-keypad.kl \
    $(LOCAL_PATH)/keylayout/ft5x06.kl:system/usr/keylayout/ft5x06.kl \
    $(LOCAL_PATH)/keylayout/h2w_headset.kl:system/usr/keylayout/h2w_headset.kl \
    $(LOCAL_PATH)/keylayout/sensor00fn11.kl:system/usr/keylayout/sensor00fn11.kl

# 硬件特性声明
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:system/etc/permissions/android.hardware.audio.low_latency.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:system/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:system/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:system/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:system/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:system/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:system/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:system/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:system/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:system/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:system/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:system/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:system/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:system/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:system/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:system/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.software.sip.voip.xml:system/etc/permissions/android.software.sip.voip.xml

# Overlay
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# WiFi (BCM4343, wpa 0.8.x)
PRODUCT_PACKAGES += \
    libwpa_client \
    wpa_supplicant \
    hostapd

# GPS
PRODUCT_PACKAGES += \
    gps.lte26007

# 双卡双待 (dsds) - Leadcore 修改版 RIL 栈由 vendor 提供,
# 需从源码包中剔除同名的标准模块避免覆盖
PRODUCT_PACKAGES := $(filter-out rild libril libreference-ril librilutils bluetooth.default libbt-hci libbt-utils audio.a2dp.default,$(PRODUCT_PACKAGES))

# FM 收音机
PRODUCT_PACKAGES += \
    FM2 \
    libqcomfm_jni \
    qcom.fmradio \
    Torch

# 通用移动网络接口
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.lc.msms=221 \
    persist.sys.lc.dual2single=1 \
    persist.sys.lc.dynamic.rat=1 \
    persist.sys.lc.master.card=10 \
    persist.sys.lc.def.cs=0 \
    persist.sys.lc.def.ps=0 \
    persist.sys.lc.def.sms=0 \
    persist.sys.lc.network.model=3 \
    persist.sys.lc.network.select.mode=1 \
    persist.sys.lc.preferred.network.mode=1

# 系统属性
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hw.lcd_width=720 \
    ro.hw.lcd_height=1280 \
    ro.sf.lcd_density=320 \
    wifi.interface=wlan0 \
    ro.fm.devicename=bcm4343_b2 \
    ro.opengles.version=196608 \
    ro.telephony.default_network=101 \
    telephony.lteOnGsmDevice=1 \
    ro.telephony.ril.v3=lc \
    ro.ril.sanitize_mpnss=0 \
    ro.telephony.call_ring.multiple=false \
    ro.ril.resend.sms.full=1 \
    ro.ril.modem.pb=0 \
    ro.ril.socket.name=rild0

# Dalvik heap (1GB RAM)
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.heapstartsize=8m \
    dalvik.vm.heapgrowthlimit=96m \
    dalvik.vm.heapsize=256m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=2m \
    dalvik.vm.heapmaxfree=8m

# 其他
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.button_jack_profile=volume \
    persist.sys.button_jack_switch=0 \
    keyguard.no_require_sim=true

PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    persist.sys.usb.config=mtp,adb

PRODUCT_AAPT_CONFIG := normal hdpi xhdpi
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Inherit vendor blobs
$(call inherit-product, vendor/xiaomi/lte26007/lte26007-vendor.mk)
