# Huawei MateBook E (DRC-WXX) macOS Tahoe 26.7.5 完美黑苹果补丁集

实机验证：2026-12-30，MateBook E 2022 不带触摸笔版（DRC-WXX），macOS Tahoe **26.7.5 (25G450)**，双系统 Windows 11。
全功能：内屏 OLED HiDPI + Metal 2、触摸屏、磁吸键盘/五指触控板、Wi-Fi、蓝牙（鼠标+耳机）、四扬声器、外接屏、开机默认进 macOS。

> [!WARNING]
> **新手必读：刚装好时蓝牙和触摸大概率是坏的，这是正常的，都能修，不要重装！**
> - **蓝牙能搜索到设备但连不上**（鼠标一直转圈、耳机连上无声又断开）：基础 EFI 的蓝牙驱动在 Tahoe 上有已知问题，按下面第 5、6 步打两个修复包即可。
> - **触摸屏完全没反应**：尤其是**原生不带触摸笔**的版本，触摸描述符只有 364 字节，驱动默认只认带笔版的 483 字节。按第 7 步换上本仓库的触摸修复编译版驱动即可。
> - **首次进系统引导（OOBE）卡成幻灯片也是正常的**：没装显卡加速包之前，CPU 要同时处理系统解包、后台索引，还要硬生生软件绘制 2560x1600 的每一帧画面，几十秒才刷新一帧、鼠标挪一下等半天都很常见。别以为装坏了、别反复强制关机，耐心熬过设置助理进桌面，打上 WhateverXe Graphics 显卡包重启，立刻流畅。设置时能用键盘就用键盘，点完一下等它反应，不要连点。

> - 三个修复都已在实机（2026-12-30）验证可完美解决，顺序不要乱：先耳机修复、再鼠标修复、最后触摸修复。

## 新手操作顺序（照着做）
1. 按 [Huajidows/DRC-WXX-Hackintosh](https://github.com/Huajidows/DRC-WXX-Hackintosh) 装好 macOS Tahoe 26.7.5 和基础 EFI，进桌面
2. 装 WhateverXe Graphics 显卡包（上游 releases），重启确认 HiDPI 和流畅度
3. 声卡：`kexts/VoodooHDA.kext.zip` 解压后装到 /Library/Extensions，重建缓存，隐私设置里允许加载，重启，输出选 4CH
4. EFI 拷入内置硬盘并注册 OpenCore 启动项（见原仓库说明），确认无 U 盘开机进 macOS
5. **修蓝牙耳机**：解压 `kexts/蓝牙修复包.zip`，双击里面的脚本，重启，耳机应有声不断联
6. **修蓝牙鼠标**：解压 `kexts/fork升级包.zip`，双击脚本，重启，鼠标进配对模式连接。⚠️ 不要只单独换蓝牙驱动，必须用这个包（里面 WhateverXe 是兼容版，单独换会开机循环）
7. **修触摸屏**：解压 `kexts/WhateverXe-触摸修复编译版.kext.zip`，把 WhateverXe.kext 替换进 EFI/OC/Kexts（先备份旧的），重启，手指点屏幕应有反应
8. **生成唯一三码**：双击 `scripts/生成唯一三码.command`，重启后在 OpenCore 菜单 Reset NVRAM，再登录 Apple ID
9. 若重置 NVRAM 后开机进 Windows：F12 选 HDD Device 1，或在 Windows 管理员运行 `scripts/修复开机顺序.bat`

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

## 声音（2026-12-30 晚实机验证的已知好配置，别乱改）
`kexts/VoodooHDA.kext.zip` 装到 /Library/Extensions 并重建缓存，输出选 4CH (Green+Black Rear)，四扬声器出声、音量偏小，软件增益弥补。
- **VoodooHDA 的 `Vectorize` 必须保持 `true`**。关掉会让声道重映射走另一条路径，左右反相抵消、声音像蚊子叫（实测）。
- **音频 MIDI 设置里扬声器布局保持 1/2/3/4，平衡滑块居中**。布局实验会持久化并翻转左右，改乱了很难找回。
- 耳机孔能用但是单声道（左右合并在中间），暂未修；为保住内放不建议为它再动声卡配置。
- HDMI 外接屏暂无音频输出，未修。
- 声卡脚本跑完立刻重启，重启前别碰音频设置，热加载容易卡死；卡死进恢复模式删 VoodooHDA.kext 即可回滚。
详见 `docs/声道事故复盘-2026-12-30.md`。

## 显示缩放
触摸修复版 WhateverXe 若基于原仓库源码编译，会缺 cuxc fork 的 DSI 缩放修复，表现为显示缩放调节后画面不全屏。
正确做法是把 cuxc fork 的 `kern_xe.cpp`（含缩放修复）与 364 字节触摸修复合并后再编译（合并版已实机验证：触摸、缩放、蓝牙同时正常）。

## 脚本
- `scripts/安装触摸修复.zip`：给自编译 WhateverXe 打蓝牙兼容补丁、备份旧驱动、装入 EFI
- `scripts/修复开机顺序.bat`：Windows 管理员运行，恢复 OpenCore 默认启动（重置 NVRAM 后需要）
- `scripts/触摸诊断*.zip`：收集 HID 描述符诊断

## 已知小问题
- 带磁吸键盘关机会重启（键盘唤醒），关机前拆键盘
- 开机顺序偶尔被 Windows 抢，F12 选 HDD Device 1
- Apple Music 在线流媒体 FairPlay 报错 -15842（Intel 核显通病）
- 耳机孔单声道、HDMI 无音频（见声音一节）
- 陀螺仪/方向感应无驱动，屏幕不会自动旋转（macOS 本身也没有平板式自动旋转），竖屏在显示设置手动选
- 雷电/USB4 扩展坞无声，普通 USB3 模式扩展坞/外接屏正常；接外屏瞬间内屏可能短暂花屏几秒自恢复

## 致谢
Huajidows、cuxc、b00t0x、hexxyan、lshbluesky 及所有上游作者。
