#!/usr/bin/env python3
"""lte26007 OTA 联芯布局适配脚本

CM 标准把 boot.img 整包写入 ramdisk 分区, 但联芯布局:
  kernel 分区 (p10, 6MB)          <- 裸 zImage
  ramdisk_amt1 分区 (p12, 1MB)    <- 纯 gzip cpio (无 bootimg 头), bootloader 实际加载它
  ramdisk 分区 (p11, 1MB)         <- 另一份 ramdisk 副本, bootloader 不读 (写一份作兜底)
本脚本从 OTA 的 boot.img 拆出 kernel 与 ramdisk, 改写 updater-script
分别写入对应分区 (ramdisk 同时写 p12 与 p11), 并把 CM 自编的
ramdisk-recovery.img 一并写入 p14 (ramdisk_recovery; p15 内核保持不动),
然后用 testkey 重新签名。

用法: patch-ota-for-lc.py <cm-ota.zip>
      (原包重命名为 <cm-ota.zip>.bak, 适配后的签名包写回原文件名)
"""
import os
import struct
import subprocess
import sys
import zipfile

# CM 源码树位置: 环境变量 CM_TOP 优先; 否则自动识别两种布局:
#   - device 树内 tools/: <cm-root>/device/xiaomi/lte26007/tools/ -> 上 4 级
#   - 工作区 scripts/:   <workspace>/scripts/ -> <workspace>/cm-11.0
# 勿写死开发机绝对路径 (仓库将公开发布)。
def _find_cm_top():
    env = os.environ.get("CM_TOP")
    if env:
        return env
    here = os.path.dirname(os.path.abspath(__file__))
    candidates = [
        os.path.abspath(os.path.join(here, "..", "..", "..", "..")),  # device 树 tools/
        os.path.join(os.path.dirname(here), "cm-11.0"),               # 工作区 scripts/
        os.getcwd(),                                                  # 当前目录 = 源码树
    ]
    for c in candidates:
        if os.path.exists(os.path.join(c, "build", "envsetup.sh")):
            return c
    return candidates[0]


CM = _find_cm_top()
SIGNAPK = os.path.join(CM, "out/host/linux-x86/framework/signapk.jar")
TESTKEY_PEM = os.path.join(CM, "build/target/product/security/testkey.x509.pem")
TESTKEY_PK8 = os.path.join(CM, "build/target/product/security/testkey.pk8")

BOOT_MAGIC = b"ANDROID!"


def unpack_bootimg(data):
    if data[:8] != BOOT_MAGIC:
        sys.exit("boot.img 不是合法的 Android boot image")
    (kernel_sz, _, ramdisk_sz, _, _, _, _, page_sz,
     _, _) = struct.unpack("<10I", data[8:48])
    pos = page_sz
    kernel = data[pos:pos + kernel_sz]
    pos += ((kernel_sz + page_sz - 1) // page_sz) * page_sz
    ramdisk = data[pos:pos + ramdisk_sz]
    if ramdisk[:2] != b"\x1f\x8b":
        sys.exit("ramdisk 不是 gzip (意外)")
    return kernel, ramdisk


def main(ota_path):
    # 原文件备份为 <原文件名>.bak, 新包写回原文件名
    bak_path = ota_path + ".bak"
    if os.path.exists(bak_path):
        os.unlink(bak_path)
    os.rename(ota_path, bak_path)
    print(f"原包已备份: {bak_path}")

    src = zipfile.ZipFile(bak_path, "r")
    boot_img = src.read("boot.img")
    script = src.read("META-INF/com/google/android/updater-script").decode()

    kernel, ramdisk = unpack_bootimg(boot_img)
    print(f"kernel: {len(kernel)} 字节, ramdisk: {len(ramdisk)} 字节")

    # CM 自编 recovery ramdisk (同目录 out 产物): 顺带刷到 p14, 保证 OTA 刷完后
    # rec 就是与系统同源的 CM recovery; p15 (kernel_recovery) 保持官方内核不动。
    rec_path = os.path.join(os.path.dirname(os.path.abspath(ota_path)),
                            "ramdisk-recovery.img")
    if not os.path.exists(rec_path):
        sys.exit(f"未找到 {rec_path} (CM 编译产物 ramdisk-recovery.img)")
    rec = open(rec_path, "rb").read()
    if rec[:2] != b"\x1f\x8b":
        sys.exit("ramdisk-recovery.img 不是 gzip (意外)")
    if len(rec) > 3 * 1024 * 1024:
        sys.exit(f"ramdisk-recovery.img {len(rec)} 字节超过 p14 (3MB) 分区容量")
    print(f"ramdisk-recovery: {len(rec)} 字节")

    # ★ p12 (ramdisk_amt1) 才是 bootloader 实际加载的启动 ramdisk; p11 (ramdisk)
    #   是无效副本, 但写一份作兜底 (与手动 dd 流程双写一致)。漏写 p12 会导致
    #   从官方状态刷入后 p12 残留 MIUI ramdisk, 而 p10 已是 CM 内核 → 无法启动。
    old = 'package_extract_file("boot.img", "/dev/block/platform/comip-mmc.1/by-name/ramdisk");'
    new = ('package_extract_file("kernel.img", "/dev/block/platform/comip-mmc.1/by-name/kernel");\n'
           'package_extract_file("ramdisk.img", "/dev/block/platform/comip-mmc.1/by-name/ramdisk_amt1");\n'
           'package_extract_file("ramdisk.img", "/dev/block/platform/comip-mmc.1/by-name/ramdisk");\n'
           'package_extract_file("ramdisk-recovery.img", "/dev/block/platform/comip-mmc.1/by-name/ramdisk_recovery");')
    if old not in script:
        sys.exit("updater-script 中未找到 boot.img 写入行 (结构变化?)")
    script = script.replace(old, new)

    # ★ 固化 EGL/OMX symlink: /system 是 ro 挂载, init.target.rc 的 symlink
    #   在开机时无法创建, 必须由刷机脚本在 recovery rw 挂载期间创建
    #   (tar 载荷另有等价条目; 两处都幂等)。
    mark = 'package_extract_dir("system", "/system");'
    if mark in script and "libEGL_mali" not in script:
        sym = (mark + "\n"
               'symlink("libGLES_mali.so", "/system/lib/egl/libEGL_mali.so", '
               '"/system/lib/egl/libGLESv1_CM_mali.so", '
               '"/system/lib/egl/libGLESv2_mali.so");\n'
               'symlink("libon2_stagefrighthw.so", "/system/lib/libstagefrighthw.so");')
        script = script.replace(mark, sym, 1)
        print("updater-script: 已添加 EGL/OMX symlink 指令")

    # 重写 zip (先未签名的中间产物)
    tmp_out = ota_path + ".unsigned"
    with zipfile.ZipFile(tmp_out, "w") as dst:
        for item in src.infolist():
            if item.filename == "META-INF/com/google/android/updater-script":
                dst.writestr(item, script)
            elif item.filename == "boot.img":
                continue  # 不再需要整包 boot.img
            else:
                dst.writestr(item, src.read(item.filename))
        dst.writestr("kernel.img", kernel)
        dst.writestr("ramdisk.img", ramdisk)
        dst.writestr("ramdisk-recovery.img", rec)
    src.close()

    # 用 CM testkey 重签名 (CWM 可验证)
    if os.path.exists(SIGNAPK):
        subprocess.check_call([
            "java", "-jar", SIGNAPK, "-w", TESTKEY_PEM, TESTKEY_PK8,
            tmp_out, ota_path])
        os.unlink(tmp_out)
    else:
        os.rename(tmp_out, ota_path)
        print("警告: 未找到 signapk.jar, 产物未签名 (CWM 需关闭验签)")

    print(f"完成: {ota_path}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
