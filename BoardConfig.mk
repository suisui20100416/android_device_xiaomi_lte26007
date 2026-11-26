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

#
# 红米2A (lte26007 / HM2014502) - Leadcore LC1860 平台
#
# 参数来源: 官方 ROM lte26007_images_V9.2.3.0.KHLCNEK (Android 4.4.4 KTU84Q)
#

DEVICE_PATH := device/xiaomi/lte26007

# 架构
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_SMP := true
ARCH_ARM_HAVE_NEON := true
ARCH_ARM_HAVE_TLS_REGISTER := true

# 平台
TARGET_BOARD_PLATFORM := lc1860
TARGET_BOOTLOADER_BOARD_NAME := leadcoreinnopower
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# 断言 (fastboot getvar product 兼容两种名称)
TARGET_OTA_ASSERT_DEVICE := lte26007,wt26047

# 内核
TARGET_KERNEL_SOURCE := kernel/xiaomi/lte26007
TARGET_KERNEL_CONFIG := lte26007_phone_v1_1_defconfig
TARGET_KERNEL_ARCH := arm
TARGET_KERNEL_HEADER_ARCH := arm
BOARD_KERNEL_IMAGE_NAME := zImage
# 内核 host 工具用 gcc-11 (系统 gcc 默认 C23, 3.10 内核老代码如 unifdef.c 的
# constexpr 变量名与 C23 关键字冲突)
MAKE_FLAGS += HOSTCC=gcc-11 HOSTCXX=g++-11 HOSTCFLAGS="-Wno-error"

BOARD_KERNEL_CMDLINE :=
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)

# 分区 (联芯布局: kernel + ramdisk 分离分区, boot.img 仅为打包产物;
# kernel_recovery/ramdisk_recovery 分区实际分开刷写, 容量远大于单 boot.img,
# 此处声明值仅用于构建系统的保护检查)
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1476395008
BOARD_USERDATAIMAGE_PARTITION_SIZE := 6107653376
BOARD_CACHEIMAGE_PARTITION_SIZE := 134217728
BOARD_FLASH_BLOCK_SIZE := 131072

# 文件系统
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4

# Recovery (CWM)
TARGET_RECOVERY_PIXEL_FORMAT := "BGRA_8888"
BOARD_HAS_NO_SELECT_BUTTON := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab

# WiFi (Broadcom BCM4343, bcmdhd 内置=y)
BOARD_WLAN_DEVICE := bcmdhd
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_bcmdhd
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_bcmdhd
WIFI_DRIVER_FW_PATH_STA := "/system/etc/firmware/fw_bcmdhd.bin"
WIFI_DRIVER_FW_PATH_AP := "/system/etc/firmware/fw_bcmdhd_apsta.bin"
WIFI_DRIVER_FW_PATH_P2P := "/system/etc/firmware/fw_bcmdhd_apsta.bin"
# 驱动模块加载名是 bcmdhd（不是 dhd）；路径写错 → fwreload 失败 → 固件不加载 → wlan0 UP EPERM
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/bcmdhd/parameters/firmware_path"

# 蓝牙 (Broadcom BCM4343, UART ttyS2, HAL 为 vendor blob)
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_BCM := true
BOARD_BLUETOOTH_BDROID_BKLD := true

# 图形 (Mali Midgard)
USE_OPENGL_RENDERER := true
BOARD_EGL_CFG := $(DEVICE_PATH)/egl.cfg
TARGET_RUNNING_WITHOUT_SYNC_FRAMEWORK := true

# HWComposer
BOARD_USES_HWC := true

# 允许构建时缺失依赖 (老平台兼容)
ALLOW_MISSING_DEPENDENCIES := true

# SELinux (移植期: 主要域 permissive, 详见 sepolicy/permissive.te)
BOARD_SEPOLICY_DIRS += device/xiaomi/lte26007/sepolicy
BOARD_SEPOLICY_UNION += permissive.te
