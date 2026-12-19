#!/usr/bin/env bash
set -Eeuo pipefail

PACKAGE="org.kage049754.blackjackrequiem"
DEVICE_ID="${ANDROID_SERIAL:-emulator-5554}"
APK_PATH="${APK_PATH:-build/BlackjackRequiem-emulator-x86_64.apk}"
EVIDENCE_DIR="${EVIDENCE_DIR:-runtime-evidence}"
EXPECTED_READY_MARKER="${EXPECTED_READY_MARKER:-BLACKJACK_REQUIEM_SCENE_READY}"

mkdir -p "$EVIDENCE_DIR"

capture_runtime_failure() {
  local exit_code=$?
  local failed_command="$BASH_COMMAND"
  trap - EXIT
  if (( exit_code == 0 )); then
    return 0
  fi
  set +e
  printf 'ANDROID_SMOKE_EXIT_CODE=%s\nFAILED_COMMAND=%s\nDEVICE_ID=%s\n' "$exit_code" "$failed_command" "$DEVICE_ID" > "$EVIDENCE_DIR/failure.txt"
  adb devices -l > "$EVIDENCE_DIR/adb-devices.txt" 2>&1
  adb -s "$DEVICE_ID" get-state > "$EVIDENCE_DIR/device-state.txt" 2>&1
  adb -s "$DEVICE_ID" shell getprop sys.boot_completed > "$EVIDENCE_DIR/boot-complete.txt" 2>&1
  adb -s "$DEVICE_ID" shell service check package > "$EVIDENCE_DIR/package-service.txt" 2>&1
  adb -s "$DEVICE_ID" shell service list > "$EVIDENCE_DIR/services.txt" 2>&1
  adb -s "$DEVICE_ID" shell ps -A > "$EVIDENCE_DIR/processes.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state-failure.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities-failure.txt" 2>&1
  if [[ -n "${APP_PID:-}" ]]; then
    adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat-failure.txt" 2>&1
  fi
  adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-failure.txt" 2>&1
  adb -s "$DEVICE_ID" exec-out screencap -p > "$EVIDENCE_DIR/failure-screen.png" 2> "$EVIDENCE_DIR/screencap-result.txt"
  printf 'failure_screenshot_exit=%s\n' "$?" >> "$EVIDENCE_DIR/screencap-result.txt"
  if [[ ! -s "$EVIDENCE_DIR/failure-screen.png" ]]; then
    echo "Failure screenshot was empty." >> "$EVIDENCE_DIR/screencap-result.txt"
  fi
  {
    echo "Android emulator runtime failure diagnostics (exit $exit_code)."
    cat "$EVIDENCE_DIR/failure.txt"
    for diagnostic in "$EVIDENCE_DIR/readiness.txt" "$EVIDENCE_DIR/orientation-ready.txt" "$EVIDENCE_DIR/package-path-before-launch.txt" "$EVIDENCE_DIR/launch.txt"; do
      if [[ -s "$diagnostic" ]]; then
        echo "--- $(basename "$diagnostic") ---"
        tail -n 10 "$diagnostic"
      fi
    done
    for diagnostic in "$EVIDENCE_DIR/app-logcat-failure.txt" "$EVIDENCE_DIR/logcat-failure.txt"; do
      if [[ -s "$diagnostic" ]]; then
        echo "--- $(basename "$diagnostic"): relevant tail ---"
        grep -Ei 'BLACKJACK_REQUIEM|FATAL EXCEPTION|Fatal signal|SCRIPT ERROR|ANR in|SIGSEGV|SIGABRT|godot.*(ERROR|Error)' "$diagnostic" | tail -n 20
        tail -n 10 "$diagnostic"
      fi
    done
  } > "$EVIDENCE_DIR/failure-summary.txt"
  cat "$EVIDENCE_DIR/failure-summary.txt" >&2
  if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    cat "$EVIDENCE_DIR/failure-summary.txt" >> "$GITHUB_STEP_SUMMARY"
  fi
  local annotation
  annotation="$(tr '\n' ' ' < "$EVIDENCE_DIR/failure-summary.txt" | cut -c1-1800 | sed -e 's/%/%25/g' -e 's/\r/%0D/g')"
  echo "::error title=Android emulator smoke diagnostics::$annotation"
  # EXIT traps also run for explicit "exit 1" acceptance failures. Preserve
  # the original status while ensuring the diagnostic collector cannot mask it.
  return 0
}
trap capture_runtime_failure EXIT

immersive_confirmation_visible() {
  awk '
    /Window #[0-9]+ .*ImmersiveModeConfirmation/ { in_immersive = 1; next }
    /Window #[0-9]+/ { in_immersive = 0 }
    in_immersive && /Surface: shown=true/ { found = 1 }
    END { exit(found ? 0 : 1) }
  ' "$EVIDENCE_DIR/window-state.txt"
}

test -s "$APK_PATH"
adb wait-for-device

package_ready=false
for attempt in $(seq 1 180); do
  device_state="$(adb -s "$DEVICE_ID" get-state 2>/dev/null || true)"
  boot_state="$(adb -s "$DEVICE_ID" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  package_state="$(adb -s "$DEVICE_ID" shell service check package 2>/dev/null || true)"
  readiness_line="attempt=$attempt state=$device_state boot=$boot_state package=$package_state"
  printf '%s\n' "$readiness_line" >> "$EVIDENCE_DIR/readiness.txt"
  if (( attempt == 1 || attempt % 10 == 0 )); then
    echo "$readiness_line"
  fi
  if [[ "$device_state" == "device" && "$boot_state" == "1" ]] && grep -qi "found" <<< "$package_state"; then
    package_ready=true
    break
  fi
  sleep 3
done

if [[ "$package_ready" != true ]]; then
  echo "Android package manager service did not become ready after boot." >&2
  exit 1
fi

# The app requests landscape. Freeze the emulator to landscape before the
# first Godot Activity is created, avoiding an Activity relaunch while the
# native engine is initializing (which can initialize Godot twice in-process).
# Keep the emulator display bound to the selected user rotation even when
# the launcher requests portrait. Without fixed-to-user-rotation, SystemUI can
# thaw the lock and leave mCurrentRotation at ROTATION_0 while user_rotation=90.
adb -s "$DEVICE_ID" shell cmd window fixed-to-user-rotation -d 0 enabled > "$EVIDENCE_DIR/fixed-to-user-rotation-command.txt"
adb -s "$DEVICE_ID" shell cmd window fixed-to-user-rotation -d 0 | tr -d '\r' > "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt"
if ! grep -qx "enabled" "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt"; then
  echo "Android emulator did not enable fixed-to-user-rotation." >&2
  cat "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt" >&2
  exit 1
fi
adb -s "$DEVICE_ID" shell cmd window user-rotation -d 0 lock 1 > "$EVIDENCE_DIR/orientation-lock-command.txt"
adb -s "$DEVICE_ID" shell cmd window user-rotation -d 0 | tr -d '\r' > "$EVIDENCE_DIR/orientation-lock-readback.txt"
# Android emulator images can report a stale/normalized shell readback (for
# example, "lock 0") even while WindowManager has applied ROTATION_90. Keep the
# raw output as evidence, but make the authoritative decision from dumpsys.
printf 'USER_ROTATION_SHELL_READBACK=%s\n' "$(tr '\n' ' ' < "$EVIDENCE_DIR/orientation-lock-readback.txt" | sed 's/[[:space:]]*$//')" > "$EVIDENCE_DIR/orientation-lock-readback-summary.txt"
orientation_ready=false
for attempt in $(seq 1 30); do
  adb -s "$DEVICE_ID" shell dumpsys window > "$EVIDENCE_DIR/display-state-before-launch.txt"
  fixed_rotation="$(grep -o 'mFixedToUserRotation=[^ ]*' "$EVIDENCE_DIR/display-state-before-launch.txt" | head -1 || true)"
  user_rotation="$(grep -o 'mUserRotation=ROTATION_[A-Z0-9_]*' "$EVIDENCE_DIR/display-state-before-launch.txt" | head -1 || true)"
  current_rotation="$(grep -o 'mCurrentRotation=ROTATION_[A-Z0-9_]*' "$EVIDENCE_DIR/display-state-before-launch.txt" | head -1 || true)"
  if [[ "$fixed_rotation" == "mFixedToUserRotation=true" && "$user_rotation" == "mUserRotation=ROTATION_90" && "$current_rotation" == "mCurrentRotation=ROTATION_90" ]]; then
    orientation_ready=true
    printf 'LANDSCAPE_ROTATION_READY_ATTEMPT=%s\nFIXED_ROTATION=%s\nUSER_ROTATION=%s\nCURRENT_ROTATION=%s\n' "$attempt" "$fixed_rotation" "$user_rotation" "$current_rotation" > "$EVIDENCE_DIR/orientation-ready.txt"
    break
  fi
  sleep 1
done
if [[ "$orientation_ready" != true ]]; then
  echo "Android emulator did not reach fixed USER_ROTATION_LOCKED / ROTATION_90 before app launch." >&2
  grep -E "mFixedToUserRotation|mUserRotationMode|mUserRotation|mCurrentRotation|mRotation" "$EVIDENCE_DIR/display-state-before-launch.txt" >&2 || true
  exit 1
fi

adb devices -l > "$EVIDENCE_DIR/adb-devices.txt"
adb -s "$DEVICE_ID" shell service check package > "$EVIDENCE_DIR/package-service.txt"
echo "Installing $APK_PATH on $DEVICE_ID"
adb -s "$DEVICE_ID" install --no-streaming -r "$APK_PATH" 2>&1 | tee "$EVIDENCE_DIR/install.txt"
# A fresh install can trigger a delayed CONFIG_ASSETS_PATHS Activity relaunch while
# Android finalizes package resources. Godot's native singleton engine cannot be
# initialized twice in the same process, so let PackageManager finish before launch.
adb -s "$DEVICE_ID" shell pm path "$PACKAGE" | tr -d '\r' > "$EVIDENCE_DIR/package-path-after-install.txt"
if ! grep -q '^package:' "$EVIDENCE_DIR/package-path-after-install.txt"; then
  echo "Installed APK package path was not available from PackageManager." >&2
  cat "$EVIDENCE_DIR/package-path-after-install.txt" >&2
  exit 1
fi
adb -s "$DEVICE_ID" shell dumpsys package "$PACKAGE" > "$EVIDENCE_DIR/package-state-after-install.txt"
sleep 5
adb -s "$DEVICE_ID" shell pm path "$PACKAGE" | tr -d '\r' > "$EVIDENCE_DIR/package-path-before-launch.txt"
if ! cmp -s "$EVIDENCE_DIR/package-path-after-install.txt" "$EVIDENCE_DIR/package-path-before-launch.txt"; then
  echo "Installed APK package paths changed during the bounded settle window." >&2
  diff -u "$EVIDENCE_DIR/package-path-after-install.txt" "$EVIDENCE_DIR/package-path-before-launch.txt" >&2 || true
  exit 1
fi
adb -s "$DEVICE_ID" shell dumpsys package "$PACKAGE" > "$EVIDENCE_DIR/package-state-before-launch.txt"
printf 'PACKAGE_INSTALL_SETTLE_SECONDS=5\nPACKAGE_PATH_STABLE=true\n' > "$EVIDENCE_DIR/package-install-settle.txt"
adb -s "$DEVICE_ID" shell am force-stop "$PACKAGE"
# Start asynchronously: Godot initialization can exceed am start -W's wait window on software-rendered CI emulators.
LAUNCH_STARTED_EPOCH_MS="$(python3 -c 'import time; print(time.time_ns() // 1_000_000)')"
adb -s "$DEVICE_ID" shell am start -n "$PACKAGE/com.godot.game.GodotApp" 2>&1 | tee "$EVIDENCE_DIR/launch.txt"
adb -s "$DEVICE_ID" shell dumpsys window > "$EVIDENCE_DIR/display-state-after-launch.txt"
if ! grep -q "mFixedToUserRotation=true" "$EVIDENCE_DIR/display-state-after-launch.txt" || ! grep -q "mUserRotation=ROTATION_90" "$EVIDENCE_DIR/display-state-after-launch.txt" || ! grep -q "mCurrentRotation=ROTATION_90" "$EVIDENCE_DIR/display-state-after-launch.txt"; then
  echo "Android app launch changed or lost the fixed landscape display state." >&2
  grep -E "mFixedToUserRotation|mUserRotationMode|mUserRotation|mCurrentRotation|mRotation" "$EVIDENCE_DIR/display-state-after-launch.txt" >&2 || true
  exit 1
fi

APP_PID=""
for attempt in $(seq 1 60); do
  APP_PID="$(adb -s "$DEVICE_ID" shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -n "$APP_PID" ]]; then
    break
  fi
  sleep 2
done
if [[ -z "$APP_PID" ]]; then
  echo "BLACKJACK REQUIEM process did not remain alive after launch." >&2
  exit 1
fi
printf '%s\n' "$APP_PID" > "$EVIDENCE_DIR/app-pid.txt"

# A live Android process is not proof that Godot initialized or rendered the main scene.
scene_ready=false
for attempt in $(seq 1 90); do
  APP_PID_NOW="$(adb -s "$DEVICE_ID" shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -z "$APP_PID_NOW" ]]; then
    echo "BLACKJACK REQUIEM process exited before main-scene readiness." >&2
    exit 1
  fi
  adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
  if grep -q "$EXPECTED_READY_MARKER" "$EVIDENCE_DIR/app-logcat.txt"; then
    scene_ready=true
    SCENE_READY_EPOCH_MS="$(python3 -c 'import time; print(time.time_ns() // 1_000_000)')"
    printf 'SCENE_READY_ATTEMPT=%s\n' "$attempt" > "$EVIDENCE_DIR/scene-ready.txt"
    printf 'LAUNCH_STARTED_EPOCH_MS=%s\nSCENE_READY_EPOCH_MS=%s\n' "$LAUNCH_STARTED_EPOCH_MS" "$SCENE_READY_EPOCH_MS" > "$EVIDENCE_DIR/launch-timing.txt"
    break
  fi
  if (( attempt == 1 || attempt % 15 == 0 )); then
    echo "Waiting for $EXPECTED_READY_MARKER (attempt $attempt/90)"
  fi
  sleep 2
done
if [[ "$scene_ready" != true ]]; then
  echo "Godot did not reach $EXPECTED_READY_MARKER within 180 seconds." >&2
  exit 1
fi

sleep 3
adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-full.txt"
adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
if grep -E "wm_relaunch_resume_activity.*$PACKAGE/com.godot.game.GodotApp" "$EVIDENCE_DIR/logcat-full.txt"; then
  echo "Android recreated the Godot Activity during native startup (package asset-path/configuration relaunch)." >&2
  exit 1
fi
adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities.txt"
adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state.txt"

if grep -E "FATAL EXCEPTION|Fatal signal|SIGSEGV|SIGABRT|SCRIPT ERROR:|ERROR:|ANR in $PACKAGE|Input dispatching timed out" "$EVIDENCE_DIR/app-logcat.txt"; then
  echo "Android runtime log contains a fatal app error or app-scoped ANR." >&2
  exit 1
fi
if grep -Eiq "Application Not Responding|ANR dialog|Process system isn't responding" "$EVIDENCE_DIR/window-state.txt"; then
  echo "Android emulator has an active system/application ANR dialog." >&2
  exit 1
fi
if grep -E "mTopFullscreenOpaqueWindowState=.*Splash Screen" "$EVIDENCE_DIR/activities.txt"; then
  echo "Android activity is still showing the splash screen after the main-scene-ready marker." >&2
  exit 1
fi
if ! grep -E "topResumedActivity=.*$PACKAGE/com.godot.game.GodotApp|mResumedActivity:.*$PACKAGE/com.godot.game.GodotApp" "$EVIDENCE_DIR/activities.txt"; then
  echo "Godot activity is not the resumed activity after scene readiness." >&2
  exit 1
fi

: > "$EVIDENCE_DIR/immersive-overlay-dismissal.txt"
if immersive_confirmation_visible; then
  echo "IMMERSIVE_CONFIRMATION=visible" | tee -a "$EVIDENCE_DIR/immersive-overlay-dismissal.txt"
  # Save the visible overlay and resolve the GOT IT control from Android's
  # accessibility hierarchy. This avoids guessing input coordinates across
  # rotated physical/logical display coordinate spaces.
  adb -s "$DEVICE_ID" exec-out screencap -p > "$EVIDENCE_DIR/immersive-overlay-before-dismiss.png"
  screenshot_info="$(file "$EVIDENCE_DIR/immersive-overlay-before-dismiss.png")"
  printf '%s\n' "$screenshot_info" > "$EVIDENCE_DIR/immersive-overlay-before-dismiss-info.txt"
  dimensions="$(sed -nE 's/.*PNG image data, ([0-9]+) x ([0-9]+).*/\1 \2/p' <<< "$screenshot_info")"
  screen_width="${dimensions%% *}"
  screen_height="${dimensions##* }"
  if [[ ! "$screen_width" =~ ^[0-9]+$ || ! "$screen_height" =~ ^[0-9]+$ || ! -s "$EVIDENCE_DIR/immersive-overlay-before-dismiss.png" ]]; then
    echo "Could not determine current-orientation Android screenshot dimensions." >&2
    exit 1
  fi
  timeout --kill-after=5s 30s adb -s "$DEVICE_ID" shell uiautomator dump --compressed /sdcard/immersive-overlay-window.xml > "$EVIDENCE_DIR/uiautomator-dump.txt" 2>&1
  adb -s "$DEVICE_ID" shell cat /sdcard/immersive-overlay-window.xml > "$EVIDENCE_DIR/uiautomator-window.xml"
  test -s "$EVIDENCE_DIR/uiautomator-window.xml"
  tap_coordinates="$(python3 - "$EVIDENCE_DIR/uiautomator-window.xml" "$screen_width" "$screen_height" <<'PY'
import re
import sys
import xml.etree.ElementTree as ET

path, width_text, height_text = sys.argv[1:]
width, height = int(width_text), int(height_text)
root = ET.parse(path).getroot()
parents = {child: parent for parent in root.iter() for child in parent}
for node in root.iter("node"):
    if node.attrib.get("text") != "GOT IT":
        continue
    target = node
    ancestor = parents.get(node)
    while ancestor is not None:
        if ancestor.attrib.get("clickable") == "true":
            target = ancestor
            break
        ancestor = parents.get(ancestor)
    match = re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", target.attrib.get("bounds", ""))
    if not match:
        continue
    left, top, right, bottom = map(int, match.groups())
    x, y = (left + right) // 2, (top + bottom) // 2
    if 0 <= x < width and 0 <= y < height:
        print(x, y)
        raise SystemExit(0)
raise SystemExit("Could not locate GOT IT accessibility bounds in the Android UI hierarchy.")
PY
)"
  read -r tap_x tap_y <<< "$tap_coordinates"
  if [[ ! "$tap_x" =~ ^[0-9]+$ || ! "$tap_y" =~ ^[0-9]+$ ]]; then
    echo "UIAutomator did not return valid GOT IT tap coordinates." >&2
    exit 1
  fi
  printf 'FRAMEBUFFER_WIDTH=%s\nFRAMEBUFFER_HEIGHT=%s\nTAP_X=%s\nTAP_Y=%s\n' "$screen_width" "$screen_height" "$tap_x" "$tap_y" >> "$EVIDENCE_DIR/immersive-overlay-dismissal.txt"
  dismissed=false
  for attempt in 1 2 3; do
    echo "Dismissing visible Android immersive-mode confirmation (attempt $attempt/3) at $tap_x,$tap_y."
    adb -s "$DEVICE_ID" shell input tap "$tap_x" "$tap_y"
    sleep 1
    adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state.txt"
    if ! immersive_confirmation_visible; then
      dismissed=true
      break
    fi
  done
  if [[ "$dismissed" != true ]]; then
    echo "Android immersive-mode confirmation remained visible after three targeted dismiss attempts." >&2
    exit 1
  fi
  echo "IMMERSIVE_CONFIRMATION=dismissed" | tee -a "$EVIDENCE_DIR/immersive-overlay-dismissal.txt"
else
  echo "IMMERSIVE_CONFIRMATION=not-present" | tee -a "$EVIDENCE_DIR/immersive-overlay-dismissal.txt"
fi

# Recheck the strict runtime gates after any system-overlay dismissal, before capturing the final menu image.
adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state.txt"
adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities.txt"
if grep -Eiq "Application Not Responding|ANR dialog|Process system isn't responding" "$EVIDENCE_DIR/window-state.txt"; then
  echo "Android emulator has an active system/application ANR dialog after overlay dismissal." >&2
  exit 1
fi
if immersive_confirmation_visible; then
  echo "Android immersive-mode confirmation is still visible; refusing to save an obscured screenshot." >&2
  exit 1
fi
if ! grep -E "topResumedActivity=.*$PACKAGE/com.godot.game.GodotApp|mResumedActivity:.*$PACKAGE/com.godot.game.GodotApp" "$EVIDENCE_DIR/activities.txt"; then
  echo "Godot activity stopped being resumed while dismissing the system overlay." >&2
  exit 1
fi

adb -s "$DEVICE_ID" exec-out screencap -p > "$EVIDENCE_DIR/blackjack-requiem.png"
test -s "$EVIDENCE_DIR/blackjack-requiem.png"
file "$EVIDENCE_DIR/blackjack-requiem.png" | tee "$EVIDENCE_DIR/screenshot-file.txt" | grep -q "PNG image data"
adb -s "$DEVICE_ID" shell pidof "$PACKAGE" | tr -d '\r' > "$EVIDENCE_DIR/app-pid-after-screenshot.txt"
test -s "$EVIDENCE_DIR/app-pid-after-screenshot.txt"

# Retain emulator-only performance diagnostics; never use these values as physical-device budgets.
{
  printf 'ANDROID_EMULATOR_ONLY=true\n'
  printf 'ANDROID_API_LEVEL=%s\n' "$(adb -s "$DEVICE_ID" shell getprop ro.build.version.sdk | tr -d '\r')"
  printf 'ANDROID_RELEASE=%s\n' "$(adb -s "$DEVICE_ID" shell getprop ro.build.version.release | tr -d '\r')"
  printf 'ANDROID_MODEL=%s\n' "$(adb -s "$DEVICE_ID" shell getprop ro.product.model | tr -d '\r')"
  printf 'ANDROID_DEVICE=%s\n' "$(adb -s "$DEVICE_ID" shell getprop ro.product.device | tr -d '\r')"
  printf 'ANDROID_BUILD_FINGERPRINT=%s\n' "$(adb -s "$DEVICE_ID" shell getprop ro.build.fingerprint | tr -d '\r')"
  printf 'DISPLAY_SIZE=%s\n' "$(adb -s "$DEVICE_ID" shell wm size | tr -d '\r')"
  printf 'DISPLAY_DENSITY=%s\n' "$(adb -s "$DEVICE_ID" shell wm density | tr -d '\r')"
  rotation="$(grep -E 'mCurrentRotation=' "$EVIDENCE_DIR/display-state-after-launch.txt" | tail -1 | tr -d '\r')"
  if [[ -z "$rotation" ]]; then
    rotation="$(grep -E '^CURRENT_ROTATION=' "$EVIDENCE_DIR/orientation-ready.txt" | tail -1 | tr -d '\r' || true)"
  fi
  printf 'DISPLAY_ROTATION=%s\n' "$rotation"
  printf 'APP_PID=%s\n' "$(cat "$EVIDENCE_DIR/app-pid-after-screenshot.txt")"
} > "$EVIDENCE_DIR/runtime-device.txt"
adb -s "$DEVICE_ID" shell dumpsys meminfo "$PACKAGE" > "$EVIDENCE_DIR/meminfo.txt"
if [[ ! -s "$EVIDENCE_DIR/meminfo.txt" ]] || ! grep -Eq 'TOTAL PSS:' "$EVIDENCE_DIR/meminfo.txt"; then
  echo "Android runtime memory snapshot did not contain TOTAL PSS." >&2
  exit 1
fi
adb -s "$DEVICE_ID" shell dumpsys gfxinfo "$PACKAGE" framestats > "$EVIDENCE_DIR/gfxinfo-framestats.txt" 2>&1 || true
python3 scripts/ci/summarize_android_runtime.py --evidence-dir "$EVIDENCE_DIR"
echo "ANDROID EMULATOR SMOKE: PASS (Godot main-scene readiness marker observed, resumed activity verified, no active ANR dialog, app PID alive, screenshot and emulator diagnostics captured)"
trap - EXIT
