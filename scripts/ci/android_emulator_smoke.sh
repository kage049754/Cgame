#!/usr/bin/env bash
set -Eeuo pipefail

PACKAGE="org.kage049754.blackjackrequiem"
DEVICE_ID="${ANDROID_SERIAL:-emulator-5554}"
APK_PATH="build/BlackjackRequiem-emulator-x86_64.apk"
EVIDENCE_DIR="runtime-evidence"

mkdir -p "$EVIDENCE_DIR"

capture_runtime_failure() {
  local exit_code=$?
  trap - ERR
  set +e
  printf 'ANDROID_SMOKE_EXIT_CODE=%s\nDEVICE_ID=%s\n' "$exit_code" "$DEVICE_ID" > "$EVIDENCE_DIR/failure.txt"
  adb devices -l > "$EVIDENCE_DIR/adb-devices.txt" 2>&1
  adb -s "$DEVICE_ID" get-state > "$EVIDENCE_DIR/device-state.txt" 2>&1
  adb -s "$DEVICE_ID" shell getprop sys.boot_completed > "$EVIDENCE_DIR/boot-complete.txt" 2>&1
  adb -s "$DEVICE_ID" shell service check package > "$EVIDENCE_DIR/package-service.txt" 2>&1
  adb -s "$DEVICE_ID" shell service list > "$EVIDENCE_DIR/services.txt" 2>&1
  adb -s "$DEVICE_ID" shell ps -A > "$EVIDENCE_DIR/processes.txt" 2>&1
  adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-failure.txt" 2>&1
  adb -s "$DEVICE_ID" shell screencap -p /sdcard/blackjack-requiem-failure.png > "$EVIDENCE_DIR/screencap-result.txt" 2>&1
  adb -s "$DEVICE_ID" pull /sdcard/blackjack-requiem-failure.png "$EVIDENCE_DIR/failure-screen.png" >> "$EVIDENCE_DIR/screencap-result.txt" 2>&1
  exit "$exit_code"
}
trap capture_runtime_failure ERR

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
adb -s "$DEVICE_ID" shell monkey -p "$PACKAGE" -c android.intent.category.LAUNCHER 1 2>&1 | tee "$EVIDENCE_DIR/launch.txt"
sleep 20

adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-full.txt"
APP_PID="$(adb -s "$DEVICE_ID" shell pidof "$PACKAGE" | tr -d '\r' || true)"
if [[ -z "$APP_PID" ]]; then
  echo "BLACKJACK REQUIEM process did not remain alive after launch." >&2
  exit 1
fi

printf '%s\n' "$APP_PID" > "$EVIDENCE_DIR/app-pid.txt"
adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities.txt"
if grep -E "FATAL EXCEPTION|Fatal signal|SIGSEGV|SIGABRT|SCRIPT ERROR:|ERROR: Failed to load script" "$EVIDENCE_DIR/app-logcat.txt"; then
  echo "Android runtime log contains a fatal app error." >&2
  exit 1
fi

adb -s "$DEVICE_ID" shell screencap -p /sdcard/blackjack-requiem.png
adb -s "$DEVICE_ID" pull /sdcard/blackjack-requiem.png "$EVIDENCE_DIR/blackjack-requiem.png"
test -s "$EVIDENCE_DIR/blackjack-requiem.png"
echo "ANDROID EMULATOR SMOKE: PASS (package manager ready, APK installed, app launched, process alive, screenshot captured)"
trap - ERR
