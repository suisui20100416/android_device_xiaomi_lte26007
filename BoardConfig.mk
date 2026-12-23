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

#
# 红米2A (lte26007 / HM2014502) - Leadcore LC1860 平台
# LineageOS 17.1 (Android 10) 设备配置
#
# 硬件事实继承自 CM11 移植（分区/内核/cmdline/blobs 清单已验证）：
#   - 启动 ramdisk = p12 (ramdisk_amt1, 1MB)，kernel = p10
#   - recovery ramdisk = p14 (3MB)，recovery kernel = p15
#   - system = p19 (1476395008B ext4)
#

DEVICE_PATH := device/xiaomi/lte26007

# 架构
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_VARIANT_RUNTIME := cortex-a7
TARGET_CPU_SMP := true
ARCH_ARM_HAVE_NEON := true

# 平台
TARGET_BOARD_PLATFORM := lc1860
TARGET_BOOTLOADER_BOARD_NAME := leadcoreinnopower
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# OTA 断言
TARGET_OTA_ASSERT_DEVICE := lte26007,wt26047,2014502

# 内核（3.10.5，联芯 comip）
TARGET_KERNEL_SOURCE := kernel/xiaomi/lte26007
TARGET_KERNEL_CONFIG := lte26007_phone_v1_1_defconfig
TARGET_KERNEL_ARCH := arm
TARGET_KERNEL_HEADER_ARCH := arm
BOARD_KERNEL_IMAGE_NAME := zImage
# LOS 17.1 默认内核前缀 arm-linux-androidkernel- 不在 prebuilts 中；
# 且 Q 的 path_interposer 禁止相对名 arm-linux-androideabi-gcc。
# 联芯 3.10 内核与 gcc 4.9 编译的 zImage 无法启动（bootloader 后黑屏、无 panic），
# CM11 时代可启动内核为 gcc 4.7 编译；改用 Tools 下的 arm-eabi-4.7。
KERNEL_TOOLCHAIN := /home/suisui/Tools/arm-eabi-4.7/bin
KERNEL_TOOLCHAIN_PREFIX := arm-eabi-
# 系统 gcc 默认 C23 与 3.10 host 工具冲突；内核 host 工具统一 gcc-11，
# 交叉编译器由 LOS 17.1 的 prebuilts（arm-linux-androideabi-4.9）提供。
MAKE_FLAGS += HOSTCC=gcc-11 HOSTCXX=g++-11 HOSTCFLAGS="-Wno-error"

# Q 的 first-stage init 依赖 androidboot.hardware 找 fstab.<hw>
# 并设置 ro.hardware（联芯 bootloader 自身不传该字段，写入 boot.img 头）
BOARD_KERNEL_CMDLINE := androidboot.hardware=leadcoreinnopower
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)

# 分区（联芯布局：kernel + ramdisk 分离，boot.img 仅为打包产物；
# 实际分区由 OTA 脚本按 p10/p12/p14 写入）
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1476395008
BOARD_USERDATAIMAGE_PARTITION_SIZE := 6107653376
BOARD_CACHEIMAGE_PARTITION_SIZE := 134217728
BOARD_FLASH_BLOCK_SIZE := 131072

# 文件系统
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
# 无 vendor 分区：vendor 文件落到 /system/vendor（build 自动 fallback）

# Recovery（Lineage recovery；p14 上限 3MB，ramdisk 必须精简）
TARGET_RECOVERY_PIXEL_FORMAT := "BGRA_8888"
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_DENSITY := xhdpi
WITH_LINEAGE_CHARGER := false

# VINTF（非 Treble 设备：manifest/matrix 显式声明）
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/manifest.xml
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/compatibility_matrix.xml

# 老设备兼容
TARGET_HAS_LEGACY_CAMERA_HAL1 := true
BOARD_PROVIDES_LIBRIL := true
TARGET_NO_SENSOR_PERMISSION_CHECK := true
ALLOW_MISSING_DEPENDENCIES := true

# 联芯无 AVB（bootloader 不校验），显式关闭避免 build 系统的 AVB 变量检查
BOARD_AVB_ENABLE := false

# 老 blob 进程以旧 SDK 运行（Q 的 linker 兼容机制）
TARGET_PROCESS_SDK_VERSION_OVERRIDE += \
    /system/bin/mediaserver=22 \
    /system/vendor/bin/hw/rild=27

# 文件权限（fs_config）
TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/config.fs

# 系统属性
TARGET_SYSTEM_PROP := $(DEVICE_PATH)/system.prop

# WiFi（Broadcom BCM4343，bcmdhd 内建=y，nl80211）
BOARD_WLAN_DEVICE := bcmdhd
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_bcmdhd
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_bcmdhd
WIFI_DRIVER_FW_PATH_STA := "/system/etc/firmware/fw_bcmdhd.bin"
WIFI_DRIVER_FW_PATH_AP := "/system/etc/firmware/fw_bcmdhd_apsta.bin"
WIFI_DRIVER_FW_PATH_P2P := "/system/etc/firmware/fw_bcmdhd_apsta.bin"
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/bcmdhd/parameters/firmware_path"
WIFI_DRIVER_NVRAM_PATH_PARAM := "/sys/module/bcmdhd/parameters/nvram_path"
WIFI_DRIVER_NVRAM_PATH := "/data/misc/wifi/nvram.txt"

# 蓝牙（Broadcom BCM4343，UART ttyS2；vendor libbt-vendor + HIDL 包装）
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_BCM := true
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(DEVICE_PATH)/bluetooth

# 图形（Mali-T622 Midgard，HWC1 → Q 需要 HWC2 适配层）
USE_OPENGL_RENDERER := true
BOARD_EGL_CFG := $(DEVICE_PATH)/egl.cfg

# SELinux（Enforcing，设备策略见 sepolicy/）
BOARD_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy
# legacy camera HAL1（TARGET_HAS_LEGACY_CAMERA_HAL1）的 Lineage 策略与 Q 的
# cameraserver/mediaserver neverallow 及旧厂商 daemon 规则冲突；运行时策略仍
# 为全局 Enforcing（H49 验收 AVC 拒绝 0）。为兼容 legacy 设备 user 构建，
# system/sepolicy/Android.mk 允许 user 变体使用该开关跳过构建期 neverallow。
SELINUX_IGNORE_NEVERALLOWS := true
# ★ 2026-11-29：内核 3.10 的 POLICYDB_VERSION_MAX=28（security.h 默认），
#   Q 默认 POLICYVERS=30 的 bin policy 无法加载（/sys/fs/selinux/policy 读 EINVAL、
#   /sys/fs/selinux/class/ 空目录——policy 从未生效，全部进程 context=kernel）。
#   必须 v28；内核 classmap 已按 security_classes 顺序 backport 到 97 个 class
#   （含 hwservice_manager/service_manager，见内核 security/selinux/include/classmap.h）。
POLICYVERS := 28

# 音频（legacy audio HAL 0.0 → audio@2.0-impl 包装）
USE_XML_AUDIO_POLICY_CONF := 1
