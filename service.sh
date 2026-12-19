#!/system/bin/sh
MODDIR="${0%/*}"
CFG_DIR="/data/adb/universal_app_guard"
RESTRICTED="$CFG_DIR/restricted.list"
PRIORITY="$CFG_DIR/priority.list"
SETTINGS="$CFG_DIR/settings.conf"
FG_FILE="$CFG_DIR/foreground.txt"

# Tunggu boot selesai
until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 3
done
sleep 5

# Hanya mengunci paket inti yang benar-benar bisa menyebabkan bootloop/SystemUI crash.
# GMS (com.google.android.gms) dan aplikasi sistem opsional sekarang BISA dibatasi secara manual.
is_core_locked_pkg() {
  pkg="$1"
  case "$pkg" in
    ""|android|com.android.systemui|com.android.phone|com.android.settings|com.android.server.telecom|    com.android.shell|com.android.providers.settings|com.google.android.inputmethod*)
      return 0
      ;;
  esac
  return 1
}

get_foreground_pkg() {
  fg=$(dumpsys activity activities 2>/dev/null     | grep -m1 -E 'topResumedActivity=|mResumedActivity=|ResumedActivity:'     | sed -n 's/.* \([a-zA-Z0-9._-]*\)\/.*//p')
  if [ -z "$fg" ]; then
    fg=$(dumpsys window displays 2>/dev/null       | grep -m1 -E 'mCurrentFocus=|mFocusedApp='       | sed -n 's/.* \([a-zA-Z0-9._-]*\)\/.*//p')
  fi
  echo "$fg"
}

apply_fg_priority() {
  fg="$1"
  [ -z "$fg" ] && return
  echo "$fg" > "$FG_FILE"

  for pid in $(pidof "$fg" 2>/dev/null); do
    [ -d "/proc/$pid" ] || continue
    echo -300 > "/proc/$pid/oom_score_adj" 2>/dev/null
    for tg in /proc/"$pid"/task/*; do
      [ -f "$tg/cpuset" ] && echo "/dev/cpuset/top-app" > "$tg/cpuset" 2>/dev/null
    done
  done
}

apply_restricted_apps() {
  [ -f "$RESTRICTED" ] || return
  fg="$1"
  while IFS= read -r pkg; do
    pkg=$(echo "$pkg" | tr -d '[:space:]')
    [ -z "$pkg" ] && continue
    [ "$pkg" = "$fg" ] && continue
    is_core_locked_pkg "$pkg" && continue

    if [ "$AUTO_BUCKET" = "1" ]; then
      am set-standby-bucket "$pkg" rare >/dev/null 2>&1
    fi

    for pid in $(pidof "$pkg" 2>/dev/null); do
      [ -d "/proc/$pid" ] || continue
      echo 700 > "/proc/$pid/oom_score_adj" 2>/dev/null
    done
  done < "$RESTRICTED"
}

while true; do
  ENABLED=1
  PRIORITIZE_FG=1
  AUTO_BUCKET=1
  ALLOW_SYSTEM_RESTRICT=1
  INTERVAL=6
  [ -f "$SETTINGS" ] && . "$SETTINGS"

  if [ "$ENABLED" = "1" ]; then
    FG_PKG=$(get_foreground_pkg)
    [ "$PRIORITIZE_FG" = "1" ] && apply_fg_priority "$FG_PKG"
    apply_restricted_apps "$FG_PKG"
  fi

  sleep "${INTERVAL:-6}"
done
