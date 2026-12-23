#!/system/bin/sh
# Restart audio HAL and audioserver after boot so they reload
# audio_effects with JamesDSP (on TB-X304L the HAL starts before Magisk mounts modules).
(
  i=0
  while [ "$(getprop sys.boot_completed)" != "1" ] && [ $i -lt 120 ]; do
    sleep 1
    i=$((i + 1))
  done
  sleep 3

  LOG=/cache/jamesdsp-audio-restart.log
  MOD=/data/adb/modules/ainur_jamesdsp

  if [ ! -d "$MOD" ] || [ -f "$MOD/disable" ] || [ -f "$MOD/remove" ]; then
    echo "$(date '+%F %T') skip: ainur_jamesdsp missing or disabled" >> $LOG
    exit 0
  fi
  if [ ! -f /vendor/lib/soundfx/libjamesdsp.so ]; then
    echo "$(date '+%F %T') skip: libjamesdsp.so not mounted" >> $LOG
    exit 0
  fi
  if dumpsys media.audio_flinger 2>/dev/null | grep -qi jamesdsp; then
    echo "$(date '+%F %T') ok: libjamesdsp.so already loaded" >> $LOG
    exit 0
  fi

  stop vendor.audio-hal-2-0
  stop audioserver
  sleep 1
  start vendor.audio-hal-2-0
  sleep 2
  start audioserver
  sleep 4
  if dumpsys media.audio_flinger 2>/dev/null | grep -qi jamesdsp; then
    echo "$(date '+%F %T') restarted audio: libjamesdsp.so loaded" >> $LOG
  else
    echo "$(date '+%F %T') restarted audio: libjamesdsp.so NOT loaded" >> $LOG
  fi
) &
