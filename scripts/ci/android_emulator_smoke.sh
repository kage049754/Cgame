#!/usr/bin/env bash
set -Eeuo pipefail

PACKAGE="org.kage049754.blackjackrequiem"
DEVICE_ID="${ANDROID_SERIAL:-emulator-5554}"
APK_PATH="build/BlackjackRequiem-emulator-x86_64.apk"
EVIDENCE_DIR="runtime-evidence"

mkdir -p "$EVIDENCE_DIR"

capture_runtime_failure() {
  local exit_code=$?
  trap - EXIT
  if (( exit_code == 0 )); then
    return 0
  fi
  set +e
  printf 'ANDROID_SMOKE_EXIT_CODE=%s\nDEVICE_ID=%s\n' "$exit_code" "$DEVICE_ID" > "$EVIDENCE_DIR/failure.txt"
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
  # EXIT traps also run for explicit "exit 1" acceptance failures. Preserve
  # the original status while ensuring the diagnostic collector cannot mask it.
  return 0
}
trap capture_runtime_failure EXIT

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

adb devices -l > "$EVIDENCE_DIR/adb-devices.txt"
adb -s "$DEVICE_ID" shell service check package > "$EVIDENCE_DIR/package-service.txt"
echo "Installing $APK_PATH on $DEVICE_ID"
adb -s "$DEVICE_ID" install --no-streaming -r "$APK_PATH" 2>&1 | tee "$EVIDENCE_DIR/install.txt"
adb -s "$DEVICE_ID" shell am force-stop "$PACKAGE"
# Start asynchronously: Godot initialization can exceed am start -W's wait window on software-rendered CI emulators.
adb -s "$DEVICE_ID" shell am start -n "$PACKAGE/com.godot.game.GodotApp" 2>&1 | tee "$EVIDENCE_DIR/launch.txt"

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
  if grep -q "BLACKJACK_REQUIEM_SCENE_READY" "$EVIDENCE_DIR/app-logcat.txt"; then
    scene_ready=true
    printf 'SCENE_READY_ATTEMPT=%s\n' "$attempt" > "$EVIDENCE_DIR/scene-ready.txt"
    break
  fi
  if (( attempt == 1 || attempt % 15 == 0 )); then
    echo "Waiting for BLACKJACK_REQUIEM_SCENE_READY (attempt $attempt/90)"
  fi
  sleep 2
done
if [[ "$scene_ready" != true ]]; then
  echo "Godot main scene did not reach BLACKJACK_REQUIEM_SCENE_READY within 180 seconds." >&2
  exit 1
fi

sleep 3
adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-full.txt"
adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities.txt"
adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state.txt"

if grep -E "FATAL EXCEPTION|Fatal signal|SIGSEGV|SIGABRT|SCRIPT ERROR:|ERROR: Failed to load script|ANR in $PACKAGE|Input dispatching timed out" "$EVIDENCE_DIR/app-logcat.txt"; then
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

adb -s "$DEVICE_ID" exec-out screencap -p > "$EVIDENCE_DIR/blackjack-requiem.png"
test -s "$EVIDENCE_DIR/blackjack-requiem.png"
file "$EVIDENCE_DIR/blackjack-requiem.png" | tee "$EVIDENCE_DIR/screenshot-file.txt" | grep -q "PNG image data"
adb -s "$DEVICE_ID" shell pidof "$PACKAGE" | tr -d '\r' > "$EVIDENCE_DIR/app-pid-after-screenshot.txt"
test -s "$EVIDENCE_DIR/app-pid-after-screenshot.txt"
echo "ANDROID EMULATOR SMOKE: PASS (Godot main-scene readiness marker observed, resumed activity verified, no active ANR dialog, app PID alive, screenshot captured)"
trap - EXIT
