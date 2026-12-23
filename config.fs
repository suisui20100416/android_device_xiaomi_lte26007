# fs_config for lte26007
# 设备节点/脚本权限（Q 的 TARGET_FS_CONFIG_GEN 格式）

[system/bin/set-serial.sh]
mode: 0755
user: root
group: shell
caps: 0

[system/etc/setup_wifi_nvram.sh]
mode: 0755
user: root
group: root
caps: 0

[system/etc/bluetooth/bdaddr.txt]
mode: 0644
user: root
group: root
caps: 0

# --- 3.10 内核不支持 ambient capabilities，Q init 会忽略 rc 的 capabilities 行；
# 通过文件 capability (security.capability) 让非 root 服务在 execve 后获得所需能力。
# 对应 rc 声明的 capabilities，权限保持系统默认 0755 root:shell。
[system/vendor/bin/hw/android.hardware.bluetooth@1.0-service]
mode: 0755
user: root
group: shell
caps: BLOCK_SUSPEND NET_ADMIN SYS_NICE

[system/bin/hw/android.system.suspend@1.0-service]
mode: 0755
user: root
group: shell
caps: BLOCK_SUSPEND

[system/bin/lmkd]
mode: 0755
user: root
group: shell
caps: DAC_OVERRIDE KILL IPC_LOCK SYS_NICE SYS_RESOURCE

[system/bin/audioserver]
mode: 0755
user: root
group: shell
caps: BLOCK_SUSPEND

[system/vendor/bin/hw/android.hardware.audio@2.0-service]
mode: 0755
user: root
group: shell
caps: BLOCK_SUSPEND

[system/vendor/bin/hw/android.hardware.sensors@1.0-service]
mode: 0755
user: root
group: shell
caps: BLOCK_SUSPEND

[system/vendor/bin/hw/android.hardware.health@2.0-service]
mode: 0755
user: root
group: shell
caps: WAKE_ALARM

[system/bin/wificond]
mode: 0755
user: root
group: shell
caps: NET_ADMIN NET_RAW

[system/vendor/bin/hw/android.hardware.wifi@1.0-service.legacy]
mode: 0755
user: root
group: shell
caps: NET_ADMIN NET_RAW SYS_MODULE

[system/vendor/bin/hw/android.hardware.graphics.composer@2.1-service]
mode: 0755
user: root
group: shell
caps: SYS_NICE

[system/vendor/bin/hw/android.hardware.graphics.allocator@2.0-service]
mode: 0755
user: root
group: shell
caps: SYS_NICE

[system/bin/storaged]
mode: 0755
user: root
group: shell
caps: DAC_READ_SEARCH

[system/bin/incidentd]
mode: 0755
user: root
group: shell
caps: KILL SYS_PTRACE
