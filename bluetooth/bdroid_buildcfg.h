/*
 * Copyright (C) 2026 The LineageOS Project
 *
 * Bluetooth build config for BCM4343 (lte26007)
 */

#ifndef _BDROID_BUILDCFG_H
#define _BDROID_BUILDCFG_H

#define BTM_DEF_LOCAL_NAME "HM 2A"

/* 联芯 libbt-vendor 只支持 115200（3M/921600 被芯片 VSC 拒绝） */
#define BTA_DISABLE_DELAY 20
#define BTA_SKIP_BLE_READ_REMOTE_FEAT FALSE
#define BTA_DM_SDP_DB_SIZE 20000

#define BLE_VND_INCLUDED TRUE

#define USE_CONTROLLER_BDADDR TRUE

#endif
