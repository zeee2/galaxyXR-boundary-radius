#!/system/bin/sh
[ "$KSU" = true ] || abort 'KernelSU required'
[ "$(getprop ro.product.model)" = SM-I610 ] || abort 'SM-I610 only'
[ "$(getprop ro.build.display.id)" = UML2.260301.001.I610UEU2AZF3 ] || abort 'AZF3 only'
hash=$(sha256sum /system_ext/priv-app/XrSystemUI/XrSystemUI.apk)
[ "${hash%% *}" = 0739dfbcd7c4df03cf3396b0c1f5101ce1e854af9eb20302600adbbef70a6532 ] || abort 'SystemUI differs'
old=/data/adb/modules/gxr_boundary_radius
if [ -d "$old" ]; then
  if [ -f "$old/control.sh" ] && grep -q 'restore)' "$old/control.sh"; then
    sh "$old/control.sh" restore || abort 'Old module restore failed'
  fi
fi
set_perm_recursive "$MODPATH" 0 0 0755 0644
for script in control.sh action.sh service.sh uninstall.sh; do set_perm "$MODPATH/$script" 0 0 0755; done
touch "$MODPATH/disable"
ui_print 'Installed DISABLED. No metamodule required.'
ui_print 'Enable module, open WebUI, save radius. No reboot needed to tune.'
