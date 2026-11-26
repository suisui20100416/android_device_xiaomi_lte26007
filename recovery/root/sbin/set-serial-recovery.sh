#!/sbin/sh
# rec 下序列号: 从 amt 分区读 /amt/sn.txt 写入 USB gadget iSerial
# (对应系统侧 /system/bin/set-serial.sh; ro.serialno 由 adbd 的
#  set_serial_from_amt 在启动时设置, 此处保证主机 adb devices 显示的序列号)
export PATH=/sbin:/system/bin
SN=$(cat /amt/sn.txt 2>/dev/null | tr -d ' \r\n')
[ -z "$SN" ] && exit 0
echo "$SN" > /sys/class/android_usb/android0/iSerial
