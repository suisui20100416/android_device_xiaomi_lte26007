#!/system/bin/sh
# lte26007: 从 amt 产线分区读取设备序列号 (/amt/sn.txt),
# 设置 ro.serialno (Settings -> 关于手机 -> 序列号 / Build.SERIAL)
# 与 USB gadget iSerial (主机端 adb devices 显示)。
# 由 init.target.rc 在 post-fs-data 阶段调用 (早于 adbd 启动/USB enable)。
#
# ★ 两个已知坑:
# 1. 不能把 "$(cat /amt/sn.txt)" 直接写进 init.target.rc 的 exec 参数:
#    init 的 expand_props 会把 $ 当属性引用解析并报 "prop name too long"。
# 2. init 的 exec 环境 PATH=/usr/bin:/bin (不含 /system/bin), 脚本内
#    必须显式 export PATH, 否则 cat/tr/setprop 全部 not found。

export PATH=/system/bin:/system/xbin

SN=$(cat /amt/sn.txt 2>/dev/null | tr -d ' \r\n')
[ -z "$SN" ] && exit 0

# ro.serialno 平时不可改, property_service 对 "空 -> 非空" 特例放行一次
setprop ro.serialno "$SN"

# gadget iSerial 在 enable=1 前写入即生效
echo "$SN" > /sys/class/android_usb/android0/iSerial