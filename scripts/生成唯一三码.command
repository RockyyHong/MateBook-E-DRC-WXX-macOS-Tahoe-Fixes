#!/bin/bash
# 生成唯一 SMBIOS 三码 (MacBookPro16,2) 并写入所有挂载的 EFI config.plist
# 每次运行生成全新随机值，不含任何人的真实序列号。写入前自动备份 config。
set -e
rand() { LC_ALL=C tr -dc 'ABCDEFGHJKLMNPQRSTUVWXYZ0123456789' < /dev/urandom | head -c "$1"; }
SERIAL="C02$(rand 9)"
MLB="C02$(rand 14)"
UUID=$(uuidgen)
ROM=$(openssl rand -hex 6)
echo "Serial: $SERIAL"; echo "MLB: $MLB"; echo "UUID: $UUID"; echo "ROM: $ROM"
# 挂载所有 EFI 分区
for d in $(diskutil list | awk '/EFI/ {print $NF}' | grep -E '^disk[0-9]+s[0-9]+$'); do
  diskutil mount "$d" >/dev/null 2>&1 || true
done
COUNT=0
for cfg in /Volumes/*/EFI/OC/config.plist; do
  [ -f "$cfg" ] || continue
  cp "$cfg" "$cfg.bak-$(date +%Y%m%d%H%M%S)"
  plutil -replace PlatformInfo.Generic.SystemSerialNumber -string "$SERIAL" "$cfg"
  plutil -replace PlatformInfo.Generic.MLB -string "$MLB" "$cfg"
  plutil -replace PlatformInfo.Generic.SystemUUID -string "$UUID" "$cfg"
  plutil -replace PlatformInfo.Generic.ROM -data "$ROM" "$cfg"
  echo "Updated: $cfg"; COUNT=$((COUNT+1))
done
echo "Done. Updated $COUNT config(s). 重启后在 OpenCore 菜单 Reset NVRAM 一次。"
echo "注意：重置 NVRAM 会清固件启动顺序，之后可能需要 F12 选 HDD Device 1，或在 Windows 重跑修复开机顺序.bat"
read -p "按回车关闭"
