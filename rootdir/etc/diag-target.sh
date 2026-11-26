#!/system/bin/sh
# 目标诊断 (TODO: 稳定后删除)
# 目的: 判断 init.target.rc 加载是否成功, ro.hardware 值, USB 配置是否生效
D=/data/diag-target
mkdir -p $D
sync

{
    echo "=== date: $(date)"
    echo "=== ro.hardware: [$(getprop ro.hardware)]"
    echo "=== ro.boot.hardware: [$(getprop ro.boot.hardware)]"
    echo "=== cmdline:"
    cat /proc/cmdline
    echo "=== mount:"
    mount
    echo "=== android_usb:"
    for f in state functions enable idVendor idProduct; do
        echo -n "$f="
        cat /sys/class/android_usb/android0/$f 2>/dev/null
        echo
    done
    echo "=== ffs:"
    mount | grep usb-ffs
    echo "=== adbd:"
    ps | grep adbd | grep -v grep
    echo "=== diag marks:"
    ls /data/diag-* 2>/dev/null
    echo "=== selinux:"
    getenforce
} > $D/state-early.txt 2>&1

dmesg > $D/dmesg-early.txt 2>&1
logcat -d -v time > $D/logcat-early.txt 2>&1
sync

(
    sleep 90
    logcat -d -v time > $D/logcat-90s.txt 2>&1
    dmesg > $D/dmesg-90s.txt 2>&1
    {
        echo "=== android_usb at 90s:"
        for f in state functions enable idVendor idProduct; do
            echo -n "$f="
            cat /sys/class/android_usb/android0/$f 2>/dev/null
            echo
        done
        echo "=== adbd at 90s:"
        ps | grep adbd | grep -v grep
    } > $D/state-90s.txt 2>&1
    sync
) &
