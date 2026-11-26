#!/system/bin/sh
# 启动诊断 (TODO: 稳定后移除)
D=/data/bootdiag
mkdir -p $D
# 标记脚本已执行
date > $D/script-ran.txt

{
    echo "=== uptime ==="; cat /proc/uptime
    echo "=== sys.usb props ==="; getprop | grep -E 'sys.usb|persist.sys.usb|ro.serialno|service.adb'
    echo "=== android_usb sysfs ==="
    for f in state functions enable idVendor idProduct f_ffs/aliases; do
        echo -n "$f: "; cat /sys/class/android_usb/android0/$f 2>/dev/null || echo "N/A"
    done
    echo "=== ffs mount ==="; mount | grep usb-ffs
    echo "=== adbd ==="; ps | grep adbd | grep -v grep
    echo "=== usb kernel log ==="; dmesg | grep -aiE 'android_usb|u2d|gadget' | tail -20
    echo "=== selinux ==="; getenforce
} > $D/usb-state.txt 2>&1

dmesg > $D/dmesg-boot.txt 2>&1
ps > $D/ps-boot.txt 2>&1
logcat -d -v time > $D/logcat-boot.txt 2>&1

(\
    sleep 90; \
    logcat -d -v time > $D/logcat-90s.txt 2>&1; \
    ps > $D/ps-90s.txt 2>&1; \
    cat /sys/class/android_usb/android0/state > $D/usb-state-90s.txt 2>/dev/null; \
    echo "--- functions:" >> $D/usb-state-90s.txt 2>/dev/null; \
    cat /sys/class/android_usb/android0/functions >> $D/usb-state-90s.txt 2>/dev/null; \
    echo "--- enable:" >> $D/usb-state-90s.txt 2>/dev/null; \
    cat /sys/class/android_usb/android0/enable >> $D/usb-state-90s.txt 2>/dev/null; \
    getprop | grep -E 'sys.usb|service.adb' >> $D/usb-state-90s.txt 2>/dev/null; \
    dmesg > $D/dmesg-90s.txt 2>&1; \
    sleep 60; \
    logcat -d -v time > $D/logcat-150s.txt 2>&1; \
    dmesg > $D/dmesg-150s.txt 2>&1 \
) &
