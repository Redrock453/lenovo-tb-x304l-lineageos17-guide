#!/bin/bash
# Снимок состояния планшета через ADB (до/после изменений).
# usage: TB_ADB=<TABLET_IP>:5555 ./snap-tb.sh <label>     например: ./snap-tb.sh before-brave
# TB_ADB     — адрес adb-цели (по умолчанию плейсхолдер; укажите адрес планшета в LAN)
# TB_SSH     — имя ssh-хоста из ~/.ssh/config для проверки Termux sshd (по умолчанию "tablet")
# TB_SNAPDIR — куда писать снимки (по умолчанию ./snapshots)
set -u
L="${1:?label}"
S="${TB_ADB:-<TABLET_IP>:5555}"
SSH_HOST="${TB_SSH:-tablet}"
DIR="${TB_SNAPDIR:-./snapshots}"
mkdir -p "$DIR"
OUT="$DIR/tb-x304l-$(date +%Y%m%d-%H%M%S)-${L}.txt"
A="adb -s $S shell"
{
echo "Snapshot: ${L}  $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "== adb transports =="
# серийник USB-транспорта маскируется; IP:port оставляем
adb devices -l | grep -v '^List' | sed '/^$/d' | sed -E '/^[0-9]{1,3}(\.[0-9]{1,3}){3}:[0-9]+/!s/^[^ ]+/<usb-serial>/'
echo "== versions =="
echo "release: $($A getprop ro.build.version.release | tr -d '\r')"
echo "sdk: $($A getprop ro.build.version.sdk | tr -d '\r')"
echo "abi: $($A getprop ro.product.cpu.abilist | tr -d '\r')"
echo "display: $($A getprop ro.build.display.id | tr -d '\r')"
echo "lineage: $($A getprop ro.lineage.build.version | tr -d '\r')"
echo "boot_completed: $($A getprop sys.boot_completed | tr -d '\r')"
echo "== magisk/root =="
echo "magisk -v: $($A "su -c 'magisk -v'" | tr -d '\r')"
echo "== battery =="
$A dumpsys battery | grep -E 'powered|status|level'
echo "== wlan0 =="
$A ip -4 addr show wlan0 | grep inet
echo "== df -h =="
$A df -h
echo "== free -h =="
$A free -h 2>/dev/null || $A cat /proc/meminfo | head -5
echo "== top CPU =="
$A top -b -n 1 | head -25
echo "== brave =="
$A pm list packages brave
$A dumpsys package com.brave.browser | grep -E 'versionName|versionCode=|firstInstallTime|lastUpdateTime|targetSdk|minSdk|enabled=' | head -10
echo "== termux/sshd =="
ssh -o LogLevel=ERROR -o BatchMode=yes -o ConnectTimeout=8 "$SSH_HOST" 'echo ssh-ok; command -v sshd' 2>&1 | tail -2
echo "== enabled packages =="
$A pm list packages -e | tr -d '\r' | sort
echo "== disabled packages =="
$A pm list packages -d | tr -d '\r' | sort
} > "$OUT" 2>&1
echo "$OUT"
