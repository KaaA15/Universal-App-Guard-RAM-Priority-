#!/system/bin/sh
SKIPUNZIP=1

ui_print "- Installing Universal App Guard v1.2.0..."
MODEL=$(getprop ro.product.model)
CODE=$(getprop ro.product.device)
REL=$(getprop ro.build.version.release)
SDK=$(getprop ro.build.version.sdk)
ui_print "- Device: ${MODEL:-unknown} (${CODE:-unknown})"
ui_print "- Android: ${REL:-unknown} (SDK ${SDK:-unknown})"

mkdir -p "$MODPATH/webroot"
mkdir -p /data/adb/universal_app_guard

unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >/dev/null

[ -f /data/adb/universal_app_guard/restricted.list ] || : > /data/adb/universal_app_guard/restricted.list
[ -f /data/adb/universal_app_guard/priority.list ] || : > /data/adb/universal_app_guard/priority.list
[ -f /data/adb/universal_app_guard/settings.conf ] || cat <<'EOF' > /data/adb/universal_app_guard/settings.conf
ENABLED=1
PRIORITIZE_FG=1
AUTO_BUCKET=1
ALLOW_SYSTEM_RESTRICT=1
INTERVAL=6
EOF

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm_recursive /data/adb/universal_app_guard 0 0 0755 0644
ui_print "- Done. Open WebUI from KernelSU Next."
