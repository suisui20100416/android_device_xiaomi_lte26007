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

LOCAL_PATH := device/xiaomi/lte26007

$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)

# ------------------------------------------------------------------
# Ramdisk：first-stage 必须从 ramdisk 读 fstab（/fstab.<hw>）。
# ★ 2026-11-29 实机确证：Q 的 first-stage init 挂载 /system 后会
#   SwitchRoot——ramdisk 根的全部文件（含 ueventd.<hw>.rc）被丢弃，
#   second-stage 的 ueventd 只能读到 system.img 根上那份 generic
#   ueventd.rc（/ueventd.<hw>.rc 在 SwitchRoot 后不存在！）。
#   因此设备节点权限必须走 /vendor/ueventd.rc——Q ueventd 的搜索
#   路径是 {/ueventd.rc, /vendor/ueventd.rc, /odm/ueventd.rc,
#   /ueventd.<hw>.rc}（ueventd.cpp:290，注意 vendor 根目录而非 etc/）。
#   ★ ro.secure=0 会让 Q 系统卡死在 Mi logo（init 早期挂死），已实测；
#     ro.secure 必须保持 1（user 构建默认即 1）。
# fstab 同时放 vendor/etc/：second-stage 的 mount_all（板级 rc）读 vendor 副本。
# ------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.leadcoreinnopower:$(TARGET_COPY_OUT_RAMDISK)/fstab.leadcoreinnopower \
    $(LOCAL_PATH)/rootdir/etc/fstab.leadcoreinnopower:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.leadcoreinnopower \
    $(LOCAL_PATH)/rootdir/ueventd.leadcoreinnopower.rc:$(TARGET_COPY_OUT_VENDOR)/ueventd.rc \
    $(LOCAL_PATH)/rootdir/ueventd.leadcoreinnopower.rc:$(TARGET_COPY_OUT_RAMDISK)/ueventd.leadcoreinnopower.rc

# ------------------------------------------------------------------
# 板级 init：Q 的 init.rc 自动 import /vendor/etc/init/hw/init.<ro.hardware>.rc
# init.target.rc 由板级 rc 显式 import
# ------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init.leadcoreinnopower.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.leadcoreinnopower.rc \
    $(LOCAL_PATH)/rootdir/etc/init.target.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.target.rc \
    $(LOCAL_PATH)/rootdir/etc/wpa_supplicant.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/wpa_supplicant.rc \
    $(LOCAL_PATH)/seccomp_policy/mediacodec.policy:$(TARGET_COPY_OUT_VENDOR)/etc/seccomp_policy/mediacodec.policy

# 脚本
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/set-serial.sh:$(TARGET_COPY_OUT_SYSTEM)/bin/set-serial.sh \
    $(LOCAL_PATH)/rootdir/etc/setup_wifi_nvram.sh:$(TARGET_COPY_OUT_SYSTEM)/etc/setup_wifi_nvram.sh \
    $(LOCAL_PATH)/rootdir/etc/bdaddr.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/bluetooth/bdaddr.txt

# Q system-as-root 的 / 为只读 ext4，init 的 mkdir /amt 失败；
# 在 system.img 根（TARGET_COPY_OUT_ROOT）预建 /amt 挂载点，
# init 才能 mount amt 分区（emsd NVRAM/基带依赖）。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/amt.keep:$(TARGET_COPY_OUT_ROOT)/amt/.keep

# 联芯相机 HAL1 (camera.lc1860.so) 需同时以 ro.hardware 变体名安装，
# hw_get_module(CAMERA_HARDWARE_MODULE_ID) 才会找到它（ro.hardware=leadcoreinnopower）。
PRODUCT_COPY_FILES += \
    vendor/xiaomi/lte26007/proprietary/lib/hw/camera.lc1860.so:$(TARGET_COPY_OUT_SYSTEM)/lib/hw/camera.leadcoreinnopower.so

# ------------------------------------------------------------------
# 输入设备
# ------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/comip-gpio-keys.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/comip-gpio-keys.kl \
    $(LOCAL_PATH)/keylayout/comip-keypad.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/comip-keypad.kl \
    $(LOCAL_PATH)/keylayout/ft5x06.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/ft5x06.kl \
    $(LOCAL_PATH)/keylayout/h2w_headset.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/h2w_headset.kl \
    $(LOCAL_PATH)/keylayout/sensor00fn11.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/sensor00fn11.kl

# ------------------------------------------------------------------
# 硬件特性声明（Q 非 Treble：vendor/etc/permissions）
# ------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.low_latency.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.software.sip.voip.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.sip.voip.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml

# Overlay
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# ------------------------------------------------------------------
# HAL（Q 的非 Treble legacy 组合，参考 msm8974/hlte 17.1）
# ------------------------------------------------------------------
PRODUCT_PACKAGES += \
    libon2_stagefrighthw \
    android.hardware.audio@2.0-impl \
    android.hardware.audio@2.0-service \
    android.hardware.audio.effect@2.0-impl \
    android.hardware.bluetooth@1.0-impl \
    android.hardware.bluetooth@1.0-service \
    libbt-vendor \
    android.hardware.graphics.allocator@2.0-impl \
    android.hardware.graphics.allocator@2.0-service \
    android.hardware.graphics.mapper@2.0-impl-2.1 \
    android.hardware.graphics.composer@2.1-impl \
    android.hardware.graphics.composer@2.1-service \
    android.hardware.memtrack@1.0-impl \
    android.hardware.memtrack@1.0-service \
    android.hardware.gnss@1.0-impl.legacy \
    android.hardware.gnss@1.0-service.legacy \
    android.hardware.sensors@1.0-impl \
    android.hardware.sensors@1.0-service \
    android.hardware.light@2.0-impl \
    android.hardware.light@2.0-service \
    android.hardware.vibrator@1.0-impl \
    android.hardware.vibrator@1.0-service \
    android.hardware.camera.provider@2.4-impl \
    android.hardware.camera.provider@2.4-service \
    android.hardware.wifi@1.0-service.legacy \
    android.hardware.health@2.0-service \
    android.hardware.keymaster@3.0-impl \
    android.hardware.keymaster@3.0-service \
    android.hardware.drm@1.0-impl \
    android.hardware.drm@1.0-service \
    android.hardware.renderscript@1.0-impl

# WiFi
PRODUCT_PACKAGES += \
    libwpa_client \
    wpa_supplicant \
    hostapd

# 音频策略 XML（Q 的 audio HAL 2.0 需要；primary 指向联芯 audio.primary.lc1860）
# ★ 2026-12-19：改用设备专用 audio_policy_configuration.xml：
#   AOSP 默认 XML 的 sources 属性里 "..., voice_tx" 逗号后带空格，Q 的
#   Serializer 不 trim 源名 → "no source found with name= voice_tx" 整份
#   策略解析失败回落 setDefault；且默认 XML 的 48000Hz/多流/A2DP 等与
#   联芯 legacy HAL（固定 44100 输出、halVersion 2.0）不符。设备文件按
#   CM11 vendor audio_policy.conf 的 primary 能力裁剪（deep_buffer 44100）。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/a2dp_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_audio_policy_configuration.xml

# ★ 音频策略 ENGINE 配置（2026-11-29）：缺失时 AudioPolicyEngine::loadAudioPolicyEngineConfig()
#   在 VolumeGroup::addSupportedStream() 空引用崩溃 → audioserver 崩 4 次 →
#   updatable_crashing → init 无限重启。Q 的 EngineConfig 搜索路径
#   kConfigLocationList = {/odm/etc, /vendor/etc, /system/etc}——必须放
#   /vendor/etc/ 根目录（LOCAL_VENDOR_MODULE := true 的 ETC 默认位置），
#   主配置 xi:include 其余三份，同目录。
PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/enginedefault/config/example/phone/audio_policy_engine_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_engine_configuration.xml \
    frameworks/av/services/audiopolicy/enginedefault/config/example/phone/audio_policy_engine_product_strategies.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_engine_product_strategies.xml \
    frameworks/av/services/audiopolicy/enginedefault/config/example/phone/audio_policy_engine_stream_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_engine_stream_volumes.xml \
    frameworks/av/services/audiopolicy/enginedefault/config/example/phone/audio_policy_engine_default_stream_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_engine_default_stream_volumes.xml

# GPS
PRODUCT_PACKAGES += \
    gps.lte26007

# FM 收音机（联芯 BCM4343，vendor 提供 FM 库）
PRODUCT_PACKAGES += \
    FM2 \
    libqcomfm_jni \
    qcom.fmradio \
    Torch

# 双卡双待（联芯修改版 RIL 栈由 vendor 提供，剔除 AOSP 同名模块）
PRODUCT_PACKAGES := $(filter-out libril libreference-ril librilutils bluetooth.default libbt-hci libbt-utils audio.a2dp.default,$(PRODUCT_PACKAGES))

# ------------------------------------------------------------------
# 属性
# ------------------------------------------------------------------
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hw.lcd_width=720 \
    ro.hw.lcd_height=1280 \
    ro.sf.lcd_density=320 \
    ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
    wifi.interface=wlan0 \
    ro.opengles.version=196608 \
    ro.telephony.default_network=101 \
    telephony.lteOnGsmDevice=1 \
    ro.telephony.ril.v3=lc \
    ro.ril.sanitize_mpnss=0 \
    ro.telephony.call_ring.multiple=false \
    ro.ril.resend.sms.full=1 \
    ro.ril.modem.pb=0 \
    ro.ril.socket.name=rild0 \
    persist.radio.multisim.config=dsds \
    ro.zygote=zygote32

# 联芯平台私有属性（双卡/网络模式，来自 CM11 验证）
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

# ART / 内存（1GB RAM）
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.heapstartsize=8m \
    dalvik.vm.heapgrowthlimit=96m \
    dalvik.vm.heapsize=256m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=2m \
    dalvik.vm.heapmaxfree=8m \
    dalvik.vm.usejit=true \
    dalvik.vm.usejitprofiles=true \
    pm.dexopt.install=speed \
    pm.dexopt.first-boot=speed

# 构建期全量 AOT speed：所有无模块级 filter/无预置 profile 的 system app
# 在构建时用 speed 编译（覆盖默认 quicken；仅需 ROM 构建生效，非设备端手动编译）
PRODUCT_DEX_PREOPT_DEFAULT_COMPILER_FILTER := speed

PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.button_jack_profile=volume \
    persist.sys.button_jack_switch=0 \
    keyguard.no_require_sim=true

PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    persist.sys.usb.config=adb

PRODUCT_AAPT_CONFIG := normal hdpi xhdpi
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Inherit vendor blobs
$(call inherit-product, vendor/xiaomi/lte26007/lte26007-vendor.mk)
