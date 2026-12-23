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

ifeq ($(TARGET_DEVICE),lte26007)

include $(call all-makefiles-under,$(LOCAL_PATH))

# Install the vendor OMX plugin as a proper system library module so its
# libstagefrighthw.so alias is present before /system is mounted read-only.
include $(CLEAR_VARS)
LOCAL_MODULE := libon2_stagefrighthw
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_MODULE_SUFFIX := .so
LOCAL_MODULE_TAGS := optional
LOCAL_SRC_FILES := ../../../vendor/xiaomi/lte26007/proprietary/lib/libon2_stagefrighthw.so
LOCAL_MODULE_SYMLINKS := libstagefrighthw.so
include $(BUILD_PREBUILT)

endif
