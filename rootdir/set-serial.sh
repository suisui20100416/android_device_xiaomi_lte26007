#!/system/bin/sh
# lte26007: 从 amt 产线分区读取设备序列号，写入 ro.serialno。
# 本机 bootloader 的 kernel cmdline 不含 androidboot.serialno（标准 init 无法通过
# ro.boot.serialno -> ro.serialno 自动导出），因此由 init.target.rc 在 post-fs-data
# 挂载 /amt 后调用本脚本。USB iSerial 由 init.leadcoreinnopower.rc 的 on boot 按
# 标准写法 write /sys/class/android_usb/android0/iSerial ${ro.serialno} 写入。
export PATH=/system/bin:/system/xbin

SN=$(cat /amt/sn.txt 2>/dev/null | tr -d ' \r\n')
[ -z "$SN" ] && exit 0

# ro.serialno 平时不可改, property_service 对 "空 -> 非空" 特例放行一次
setprop ro.serialno "$SN"
