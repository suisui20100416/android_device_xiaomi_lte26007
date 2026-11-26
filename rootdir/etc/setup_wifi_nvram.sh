#!/system/bin/sh
# 生成 /data/misc/wifi/nvram.txt (BCM4343 WiFi 校准)
#
# 机制 (与官方 MIUI 一致, 产线校准数据在 amt 分区):
#   模板: /system/etc/wifi/bcmdhd.cal (macaddr 为占位符 00:90:4c:c5:12:38)
#   MAC : /amt/WIFI/WIFI_nvram.txt (本机 WiFi MAC, 产线写入)
#   产物: /data/misc/wifi/nvram.txt (macaddr= 替换为本机 MAC)
# 内核 bcmdhd 编译默认 NVRAM_PATH=/data/misc/wifi/nvram.txt

NVRAM=/data/misc/wifi/nvram.txt
CAL=/system/etc/wifi/bcmdhd.cal
MACFILE=/amt/WIFI/WIFI_nvram.txt

# 已存在时只修正权限: 内核 filp_open 发生在 supplicant(wifi uid) 上下文,
# root:root 0660 会导致 EACCES -> nvram download failed -> wifi_on 失败
# 注意: Android 的 chown 无法解析用户名 "wifi" (无 /system/etc/passwd),
#       必须用数字 uid:gid = 1010:1010 (AID_WIFI)
if [ -f "$NVRAM" ]; then
    chmod 0660 "$NVRAM"
    chown 1010:1010 "$NVRAM" 2>/dev/null
    exit 0
fi

MAC=$(cat "$MACFILE" 2>/dev/null | tr -d '[:space:]')

if [ -n "$MAC" ] && [ -f "$CAL" ]; then
    sed "s/^macaddr=.*/macaddr=$MAC/" "$CAL" > "$NVRAM"
else
    # 无 amt 数据时使用模板原样 (MAC 由驱动 fallback)
    cp "$CAL" "$NVRAM" 2>/dev/null || exit 0
fi

chmod 0660 "$NVRAM"
chown 1010:1010 "$NVRAM" 2>/dev/null
