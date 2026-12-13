#!/system/bin/sh
MODDIR=${0%/*}
if ! mkdir "$MODDIR/.watch" 2>/dev/null; then
  oldpid=$(cat "$MODDIR/.watch/pid" 2>/dev/null)
  [ -z "$oldpid" ] || ! kill -0 "$oldpid" 2>/dev/null || exit 0
  rm -f "$MODDIR/.watch/pid"
  rmdir "$MODDIR/.watch" 2>/dev/null || exit 0
  mkdir "$MODDIR/.watch" || exit 0
fi
echo $$ > "$MODDIR/.watch/pid"
trap 'rm -f "$MODDIR/.watch/pid"; rmdir "$MODDIR/.watch" 2>/dev/null || true' EXIT
while [ -d "$MODDIR" ]; do
  if [ -f "$MODDIR/disable" ] || [ -f "$MODDIR/remove" ]; then
    sh "$MODDIR/control.sh" restore > "$MODDIR/last-result.txt" 2>&1 && exit 0
  elif [ "$(cat "$MODDIR/armed")" = 1 ]; then
    dm=$(cat "$MODDIR/radius.dm")
    actual=$(dumpsys activity service com.android.systemui/.SystemUIService | sed -n 's/.*boundaryRadiusMeters: *//p' | head -n 1)
    if [ "$(settings get system guardian_radius)" = 1 ] && [ -n "$actual" ] && ! awk -v a="$actual" -v dm="$dm" 'BEGIN {d=a-dm/10;if(d<0)d=-d;exit !(d<0.00001)}'; then
      sh "$MODDIR/control.sh" apply > "$MODDIR/last-result.txt" 2>&1
      result=$?
      if [ "$result" != 0 ] && [ "$result" != 75 ]; then echo 0 > "$MODDIR/armed"; fi
    fi
  fi
  sleep 4
done
