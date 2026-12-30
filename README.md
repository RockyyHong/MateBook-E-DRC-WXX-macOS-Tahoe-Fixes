# Huawei MateBook E (DRC-WXX) macOS Tahoe 26.7.5 完美黑苹果补丁集

实机验证：2026-12-30，MateBook E 2022 不带触摸笔版（DRC-WXX），macOS Tahoe **26.7.5 (25G450)**，双系统 Windows 11。
全功能：内屏 OLED HiDPI + Metal 2、触摸屏、磁吸键盘/五指触控板、Wi-Fi、蓝牙（鼠标+耳机）、四扬声器、外接屏、开机默认进 macOS。

## 实机配置（本仓库验证机）
- 机型：Huawei MateBook E 2022（DRC-WXX），**不带触摸笔版本**（触摸描述符 364 字节，无 M-Pencil 手写笔段，这是触摸修复的关键差异）
- CPU：Intel Core i5-1130G7（Tiger Lake-UP4，4 核 8 线程）
- 内存：16GB LPDDR4x 3733MHz
- 核显：Intel Iris Xe 80EU（8086:9A40），BIOS 锁定 60MB DVMT
- 屏幕：12.6 英寸 OLED 触控屏 2560x1600，双通道 MIPI DSI，HiDPI 1280x800
- SSD：512GB NVMe（慧荣 SM2262 家族），macOS 分区约 260GB + Windows 约 202GB 双系统
- 无线：Intel Wi-Fi 6 AX201 + Bluetooth 5.1
- 音频：Intel SST (8086:A0C8) + Conexant CX11970 (14F1:20D0) + FS2119 功放，四扬声器
- 输入：华为复合 USB HID 12D1:10B8（触摸屏/磁吸键盘/触控板）
- BIOS：InsydeH2O 1.35，Secure Boot 关闭，快速启动/休眠关闭，BitLocker 关闭
- 系统：macOS Tahoe 26.7.5 (25G450) + Windows 11 专业版
- SMBIOS：MacBookPro16,2（唯一三码）
- 外设验证：Logitech MX Master 3 蓝牙鼠标、AirPods Pro、外接 1080p 显示器

## 基于谁的版本
本仓库不是从零 EFI，是在以下项目基础上的修复补丁集：
- 基础 EFI：[Huajidows/DRC-WXX-Hackintosh](https://github.com/Huajidows/DRC-WXX-Hackintosh)（同款机型，作者在 26.7.3 实测）
- 蓝牙鼠标修复：[cuxc/DRC-WXX-Hackintosh](https://github.com/cuxc/DRC-WXX-Hackintosh) fork（Intel BT 2.5.4 + WhateverXe 兼容补丁）
- 显卡：[b00t0x/WhateverXe](https://github.com/b00t0x/WhateverXe) 0.8.6 + WhateverXe Graphics 0.4.6
- 蓝牙耳机 A2DP 修复：[hexxyan/BlueToolFixup-FixA2DP](https://github.com/hexxyan/BlueToolFixup-FixA2DP)

先按 Huajidows 仓库装好系统和 EFI，再依次应用下面三个修复。

## 我们自己解决的三个 bug
### 1. 蓝牙耳机连接无声、自动断联
Intel AX201 在 Tahoe 建立 A2DP 时读蓝牙时钟失败。换 hexxyan 修复版 BlueToolFixup + boot-arg `-btlfxa2dpcheck`。
→ `kexts/蓝牙修复包.zip`（双击脚本自动备份替换）

### 2. 蓝牙鼠标能搜到但配不上（BLE HID）
官方 IntelBluetoothFirmware/Patcher 2.5.0 对 Tahoe BLE 配对支持不全。用 cuxc fork 的 2.5.4 驱动 + 带兼容补丁的 WhateverXe。
**警告：单独换 2.5.4 不配兼容版 WhateverXe 会 Lilu routeMultiple panic 开机循环。**
→ `kexts/fork升级包.zip`

### 3. 触摸屏完全无反应（本仓库核心贡献）
根因：部分机器（无手写笔段）IF0 HID 描述符只有 **364 字节**，作者机器 483 字节（364+119 手写笔段）。
WhateverXe 的描述符替换条件写死 `len == 483`，364 的机器永远不触发，触摸报告被 digitizer collection 丢弃
（dmesg: `createEventForDigitizerCollection generates null event`）。
修复：`src/触摸修复.patch` 给 kern_xe.cpp 增加 364 分支（只拼 75 字节 Absolute Mouse 描述符），
基于上游 WhateverXe 0.8.6 源码重新编译，并打蓝牙兼容符号补丁。
→ 直接用编译版：`kexts/WhateverXe-触摸修复编译版.kext.zip` 替换 EFI/OC/Kexts/WhateverXe.kext
→ 自己编译：上游 0.8.6 源码 + 修改后 kern_xe.cpp + Lilu 1.7.2 头文件 + MacKernelSDK，`python3 tools/build.py --release`
已同步至原仓库 issue #2。

## 声音
`kexts/VoodooHDA.kext.zip` 装到 /Library/Extensions 并重建缓存，输出选 4CH (Green+Black Rear)，四扬声器出声但音量偏小，软件增益弥补。

## 脚本
- `scripts/安装触摸修复.zip`：给自编译 WhateverXe 打蓝牙兼容补丁、备份旧驱动、装入 EFI
- `scripts/修复开机顺序.bat`：Windows 管理员运行，恢复 OpenCore 默认启动（重置 NVRAM 后需要）
- `scripts/触摸诊断*.zip`：收集 HID 描述符诊断

## 已知小问题
- 带磁吸键盘关机会重启（键盘唤醒），关机前拆键盘
- 开机顺序偶尔被 Windows 抢，F12 选 HDD Device 1
- Apple Music 在线流媒体 FairPlay 报错 -15842（Intel 核显通病）

## 致谢
Huajidows、cuxc、b00t0x、hexxyan、lshbluesky 及所有上游作者。
