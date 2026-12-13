# GXR Boundary Radius (`v0.1.0-beta.1`)

English | [한국어 (README-KO.md)](./README-KO.md)

> **⚠️ Root Required (KernelSU / DFRoot)**
> This module **requires root access via KernelSU / DFRoot** on Samsung Galaxy XR (`SM-I610`). It will not install or run on unrooted headsets.
> For Samsung Galaxy XR (`SM-I610`) rooting instructions, see **[GalaxyXR-Forge](https://github.com/AngelDark92/GalaxyXR-Forge)**.

Runtime circular boundary radius control for Samsung Galaxy XR (`SM-I610`) via KernelSU WebUI—no metamodule, no system mount (`skip_mount`), and no modification to original system APKs.

---

## Supported Device & Firmware

This beta release strictly validates the device model, build ID, and `XrSystemUI.apk` checksum before installing or applying changes:

| Field | Required Value |
| :--- | :--- |
| **Device** | Samsung Galaxy XR (`SM-I610`) |
| **Build Display ID** | `UML2.260301.001.I610UEU2AZF3` |
| **`XrSystemUI.apk` SHA-256** | `0739dfbcd7c4df03cf3396b0c1f5101ce1e854af9eb20302600adbbef70a6532` |
| **Module Version** | `0.1.0-beta.1` (`versionCode=10001`) |
| **Author** | JINDESU |
| **Module Path** | `/data/adb/modules/gxr_boundary_radius` |

---

## Features

- **Adjustable Circular Radius**: `0.5m` to `10.0m` in `0.1m` increments (applied to the **Large** boundary; the **Small** boundary remains the default `1.5m`).
- **No Reboot Required to Tune**: Saves and applies at runtime via an Android API float overlay helper (`float-overlay.jar`), then immediately cleans up the temporary overlay.
- **5-Language Offline WebUI**:
  - Defaults to **`System (Auto)`**, resolving language in priority order from `navigator.languages` / `navigator.language` and updating live on `languagechange` (falls back to English for unsupported locales).
  - Manual selector for **Korean (`한국어`)**, **Japanese (`日本語`)**, **English (`English`)**, and **Chinese (`中文`)**, persisted in `localStorage`.
  - 100% self-contained HTML/CSS/JS with zero external CDNs or network requests.
- **Safe Defaults & Easy Restore**: Installs disabled by default (`disable`), supports instant `2.0m` reset, automatic restore on disable/uninstall, and full reset on power cycle.

---

## Installation & Usage

1. Ensure your Samsung Galaxy XR (`SM-I610`, build `UML2.260301.001.I610UEU2AZF3`) is rooted with KernelSU / DFRoot (see [GalaxyXR-Forge](https://github.com/AngelDark92/GalaxyXR-Forge)).
2. Download `galaxyXR-boundary-radius-v0.1.0-beta.1.zip` from Releases.
3. Open **KernelSU Manager** → **Modules** → **Install** and flash `galaxyXR-boundary-radius-v0.1.0-beta.1.zip`.
   - The module installs **disabled** by default for safety.
4. **Enable** the `GXR Boundary Radius` module in KernelSU Manager (saving is rejected while disabled).
5. Open the module's **WebUI** in KernelSU Manager:
   - Choose a radius between `0.5m` and `10.0m` (`0.1m` step) using the numeric input or slider.
   - Tap **Save** to apply immediately.
   - Check the **Status** panel (`saved_dm`, `runtime_radius`, `guardian_radius`, `armed`, `module_enabled`).
6. In Galaxy XR **Safety Area** settings, select **Large** boundary. If **Small** is currently selected, the saved radius will take effect when you switch to **Large**.

---

## How Runtime Apply, Reset & Restore Work

- **Temporary Float Overlay**: `control.sh` invokes `float-overlay.jar` via `app_process` to register a temporary overlay (`com.android.shell:GxrBoundaryRuntime`), briefly toggles `guardian_radius` (`1 → 0 → 1`) so `SystemUIService` reloads the cached radius, verifies `boundaryRadiusMeters` from `dumpsys`, and removes the temporary overlay immediately afterward.
- **Process Cache Only**: Original system resources remain untouched. Only the active SystemUI process cache holds the modified radius. If SystemUI restarts while the module is enabled and `armed=1`, the background watcher (`service.sh`) re-applies the saved radius automatically.
- **Do Not Toggle Safety Area During Save**: During the brief apply window, `control.sh` toggles Large → Small → Large automatically. Avoid manually changing Safety Area size while a save is in progress. Floor height, boundary center, and boundary enabled state are never modified.
- **Restoring Default (`2.0m`)**:
  - Tap **Reset to 2m** in WebUI, **or**
  - **Disable** the module in KernelSU (if `service.sh` is running, it restores within a few seconds), **or**
  - Switch Safety Area **Small → Large**, or perform a **full power cycle**, **or**
  - **Uninstall** the module (`uninstall.sh` runs `control.sh restore`).

---

## CLI Fallback (Root Shell)

You can also inspect, apply, or restore directly from a root shell (`adb shell su -c ...` or terminal):

```sh
# Check current status (saved_dm, runtime_radius, guardian_radius, armed, module_enabled)
sh /data/adb/modules/gxr_boundary_radius/control.sh status

# Save and apply a radius in decimetres (5..100, e.g. 30 = 3.0m)
sh /data/adb/modules/gxr_boundary_radius/control.sh save 30

# Restore default 2.0m and clear temporary overlay state
sh /data/adb/modules/gxr_boundary_radius/control.sh restore
```

---

## Known Limitations & Important Notes

- **Experimental Beta — Visual Distance Verification Required**: On-device testing verified runtime `boundaryRadiusMeters` updates (`2.0m → 2.1m → 3.0m → 2.0m` restore), overlay cleanup, and input validation. However, actual visual boundary wall distance, warning distance, passthrough trigger distance, and long-term endurance still require real-world headset verification.
- **Low-Light 6DoF SLAM Relocalization vs. Module Polling**: In dim or feature-poor lighting, Galaxy XR's 6DoF SLAM tracking may lose lock, relocalize, or reset guardian tracking independently of this module's 4-second `service.sh` polling loop. Treat low-light tracking loss as an environment/SLAM condition separate from module radius polling.
- **Power Loss During Apply Window**: Under normal operation, the temporary overlay is removed right after verification. If a sudden power loss or hard crash occurs during the brief registration-to-cleanup window, the overlay entry may persist; run **Reset to 2m** or `control.sh restore` to clean it up.
- **Firmware Updates**: Disable or uninstall this module before installing system/OTA firmware updates. New firmware builds with a different `Build ID` or `XrSystemUI.apk` hash are intentionally rejected for safety.
