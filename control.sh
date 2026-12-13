#!/system/bin/sh
set -eu
MODDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
NAME=GxrBoundaryRuntime
ID=com.android.shell:$NAME
helper() { CLASSPATH="$MODDIR/float-overlay.jar" app_process /system/bin FloatOverlay "$@"; }
runtime() { dumpsys activity service com.android.systemui/.SystemUIService | sed -n 's/.*boundaryRadiusMeters: *//p' | head -n 1; }
enabled() { [ ! -f "$MODDIR/disable" ] && [ ! -f "$MODDIR/remove" ]; }
check_device() {
  [ "$(id -u)" = 0 ] || return 1
  [ "$(getprop ro.product.model)" = SM-I610 ] || return 1
  [ "$(getprop ro.build.display.id)" = UML2.260301.001.I610UEU2AZF3 ] || return 1
  hash=$(sha256sum /system_ext/priv-app/XrSystemUI/XrSystemUI.apk)
  [ "${hash%% *}" = 0739dfbcd7c4df03cf3396b0c1f5101ce1e854af9eb20302600adbbef70a6532 ]
}
clear_overlay() {
  if cmd overlay list --user 0 com.android.systemui | grep -F "$ID" >/dev/null; then
    helper clear "$NAME" || { cmd overlay disable --user 0 "$ID"; return 1; }
  fi
}
refresh_large() {
  if [ "$(settings get system guardian_radius)" = 1 ]; then
    touch "$MODDIR/refresh.pending"
    settings put system guardian_radius 0
    sleep 1
    settings put system guardian_radius 1
    rm -f "$MODDIR/refresh.pending"
    sleep 1
  fi
}
recover_pending() {
  if [ -f "$MODDIR/refresh.pending" ]; then
    settings put system guardian_radius 1
    rm -f "$MODDIR/refresh.pending"
  fi
}
lock() {
  if ! mkdir "$MODDIR/.oplock" 2>/dev/null; then
    oldpid=$(cat "$MODDIR/.oplock/pid" 2>/dev/null || true)
    oldboot=$(cat "$MODDIR/.oplock/boot" 2>/dev/null || true)
    boot=$(cat /proc/sys/kernel/random/boot_id)
    if [ "$oldboot" = "$boot" ] && [ -n "$oldpid" ] && kill -0 "$oldpid" 2>/dev/null; then exit 75; fi
    rm -f "$MODDIR/.oplock/pid" "$MODDIR/.oplock/boot"
    rmdir "$MODDIR/.oplock" 2>/dev/null || exit 75
    mkdir "$MODDIR/.oplock" || exit 75
  fi
  echo $$ > "$MODDIR/.oplock/pid"
  cat /proc/sys/kernel/random/boot_id > "$MODDIR/.oplock/boot"
  trap 'clear_overlay || true; recover_pending; rm -f "$MODDIR/.oplock/pid" "$MODDIR/.oplock/boot"; rmdir "$MODDIR/.oplock" 2>/dev/null || true' EXIT
}
apply_now() {
  enabled || { echo 'Enable the module in KernelSU first' >&2; return 1; }
  check_device || { echo 'Unsupported device/SystemUI' >&2; return 1; }
  dm=$(cat "$MODDIR/radius.dm")
  case "$dm" in ''|*[!0-9]*) return 1;; esac
  [ "${#dm}" -le 3 ] && [ "$dm" -ge 5 ] && [ "$dm" -le 100 ] || return 1
  [ "$(settings get system guardian_radius)" = 1 ] || { echo 'Saved. Select Large to apply.'; return; }
  bits=$(awk -v dm="$dm" '$1==dm {print $2}' "$MODDIR/float-bits.tsv" | tr -d '\r')
  printf '%s\n' "$bits" | grep -Eq '^[0-9a-f]{8}$' || return 1
  clear_overlay || return 1
  helper register "$NAME" "$bits" || return 1
  cmd overlay enable --user 0 "$ID" || { clear_overlay; return 1; }
  refresh_large || return 1
  actual=$(runtime)
  clear_overlay || return 1
  if ! awk -v a="$actual" -v dm="$dm" 'BEGIN { d=a-dm/10; if(d<0)d=-d;exit !(a!="" && d<0.00001) }'; then
    refresh_large
    echo "Runtime verification failed ($actual). Restored preset." >&2
    return 1
  fi
  echo "Applied runtime radius: $actual m. Visual behavior requires user verification."
}
case "${1:-status}" in
  status)
    echo "saved_dm=$(cat "$MODDIR/radius.dm")"
    echo "runtime_radius=$(runtime)"
    echo "guardian_radius=$(settings get system guardian_radius)"
    echo "armed=$(cat "$MODDIR/armed")"
    if enabled; then echo module_enabled=1; else echo module_enabled=0; fi
    echo "last_result=$(cat "$MODDIR/last-result.txt" 2>/dev/null || true)"
    ;;
  save)
    dm=${2:-}
    case "$dm" in ''|*[!0-9]*) echo 'Invalid radius' >&2; exit 1;; esac
    [ "${#dm}" -le 3 ] && [ "$dm" -ge 5 ] && [ "$dm" -le 100 ] || exit 1
    check_device || exit 1
    enabled || { echo 'Enable the module in KernelSU first' >&2; exit 1; }
    lock
    dm=$(expr "$dm" + 0)
    printf '%s\n' "$dm" > "$MODDIR/radius.dm.pending"
    mv -f "$MODDIR/radius.dm.pending" "$MODDIR/radius.dm"
    echo 1 > "$MODDIR/armed"
    if ! apply_now; then echo 0 > "$MODDIR/armed"; refresh_large; exit 1; fi
    sh "$MODDIR/service.sh" >/dev/null 2>&1 &
    ;;
  apply) lock; apply_now ;;
  restore)
    lock
    echo 0 > "$MODDIR/armed"
    clear_overlay
    recover_pending
    refresh_large
    echo "Restored runtime radius: $(runtime) m"
    ;;
  *) echo 'Usage: control.sh status | save DECIMETRES | restore | apply' >&2; exit 1;;
esac
