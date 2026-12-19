#!/usr/bin/env bash
set -Eeuo pipefail

PACKAGE="org.kage049754.blackjackrequiem"
DEVICE_ID="emulator-5554"
APK_PATH="build/BlackjackRequiem-active-run-save-smoke.apk"
EVIDENCE_DIR="runtime-evidence/active-run-save-smoke"
APP_PID=""

mkdir -p "$EVIDENCE_DIR"

capture_failure() {
  local exit_code=$?
  trap - EXIT
  if (( exit_code == 0 )); then
    return 0
  fi
  set +e
  printf 'ANDROID_SAVE_SMOKE_EXIT_CODE=%s\nDEVICE_ID=%s\nAPP_PID=%s\n' "$exit_code" "$DEVICE_ID" "$APP_PID" > "$EVIDENCE_DIR/failure.txt"
  adb devices -l > "$EVIDENCE_DIR/adb-devices.txt" 2>&1
  adb -s "$DEVICE_ID" get-state > "$EVIDENCE_DIR/device-state.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state-failure.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities-failure.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys activity exit-info "$PACKAGE" > "$EVIDENCE_DIR/exit-info-failure.txt" 2>&1
  if [[ -n "$APP_PID" ]]; then
    adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat-failure.txt" 2>&1
  fi
  adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-failure.txt" 2>&1
  return 0
}
trap capture_failure EXIT

test -s "$APK_PATH"
adb wait-for-device

package_ready=false
for attempt in $(seq 1 180); do
  device_state="$(adb -s "$DEVICE_ID" get-state 2>/dev/null || true)"
  boot_state="$(adb -s "$DEVICE_ID" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  package_state="$(adb -s "$DEVICE_ID" shell service check package 2>/dev/null || true)"
  printf 'attempt=%s state=%s boot=%s package=%s\n' "$attempt" "$device_state" "$boot_state" "$package_state" >> "$EVIDENCE_DIR/readiness.txt"
  if [[ "$device_state" == "device" && "$boot_state" == "1" ]] && grep -qi "found" <<< "$package_state"; then
    package_ready=true
    break
  fi
  sleep 3
done
if [[ "$package_ready" != true ]]; then
  echo "Android package manager did not become ready." >&2
  exit 1
fi

# Keep the emulator in landscape before the Godot Activity is created.
adb -s "$DEVICE_ID" shell cmd window fixed-to-user-rotation -d 0 enabled > "$EVIDENCE_DIR/fixed-to-user-rotation-command.txt"
adb -s "$DEVICE_ID" shell cmd window fixed-to-user-rotation -d 0 | tr -d '\r' > "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt"
grep -qx "enabled" "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt"
adb -s "$DEVICE_ID" shell cmd window user-rotation -d 0 lock 1 > "$EVIDENCE_DIR/orientation-lock-command.txt"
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
  echo "Android emulator did not reach fixed landscape rotation before app launch." >&2
  grep -E "mFixedToUserRotation|mUserRotationMode|mUserRotation|mCurrentRotation|mRotation" "$EVIDENCE_DIR/display-state-before-launch.txt" >&2 || true
  exit 1
fi

echo "Installing Android save-smoke APK: $APK_PATH"
adb -s "$DEVICE_ID" install --no-streaming -r "$APK_PATH" 2>&1 | tee "$EVIDENCE_DIR/install.txt"
# This is an ephemeral CI emulator, not a user's phone. Clearing app data creates
# a known-empty user:// namespace so the preflight can prove it never overwrites.
adb -s "$DEVICE_ID" shell pm clear "$PACKAGE" 2>&1 | tee "$EVIDENCE_DIR/clear-app-data.txt"
grep -q "Success" "$EVIDENCE_DIR/clear-app-data.txt"
adb -s "$DEVICE_ID" shell am force-stop "$PACKAGE"
adb -s "$DEVICE_ID" shell am start -n "$PACKAGE/com.godot.game.GodotApp" 2>&1 | tee "$EVIDENCE_DIR/launch.txt"

for attempt in $(seq 1 60); do
  APP_PID="$(adb -s "$DEVICE_ID" shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -n "$APP_PID" ]]; then
    break
  fi
  sleep 2
done
if [[ -z "$APP_PID" ]]; then
  echo "Android save-smoke process did not start." >&2
  exit 1
fi
printf '%s\n' "$APP_PID" > "$EVIDENCE_DIR/app-pid.txt"

smoke_passed=false
for attempt in $(seq 1 90); do
  adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
  if grep -q "ACTIVE_RUN_RUNTIME_SMOKE: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
    && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_CLEANUP: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
    && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_SHUTDOWN: PASS" "$EVIDENCE_DIR/app-logcat.txt"; then
    smoke_passed=true
    printf 'SAVE_SMOKE_PASS_ATTEMPT=%s\n' "$attempt" > "$EVIDENCE_DIR/save-smoke-pass.txt"
    break
  fi
  current_pid="$(adb -s "$DEVICE_ID" shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -z "$current_pid" ]]; then
    # Allow logcat to flush the final process buffer before deciding the marker is absent.
    sleep 2
    adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
    if grep -q "ACTIVE_RUN_RUNTIME_SMOKE: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
      && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_CLEANUP: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
      && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_SHUTDOWN: PASS" "$EVIDENCE_DIR/app-logcat.txt"; then
      smoke_passed=true
      printf 'SAVE_SMOKE_PASS_ATTEMPT=%s\nPROCESS_EXITED_BEFORE_POLL=true\n' "$attempt" > "$EVIDENCE_DIR/save-smoke-pass.txt"
      break
    fi
    echo "Save-smoke app exited before emitting all three success markers." >&2
    exit 1
  fi
  if (( attempt == 1 || attempt % 15 == 0 )); then
    echo "Waiting for Android default-path save/Continue success markers (attempt $attempt/90)."
  fi
  sleep 2
done
if [[ "$smoke_passed" != true ]]; then
  echo "Android default-path save/Continue smoke did not emit its success markers within 180 seconds." >&2
  exit 1
fi

# The application prints its save/Continue and cleanup markers, then emits a
# shutdown marker only after AudioDirector teardown and a final process frame.
# Android may record the finished native process as SIGNALED(9); require the
# app-level shutdown marker and clean diagnostics before accepting termination.
process_exited=false
for attempt in $(seq 1 30); do
  current_pid="$(adb -s "$DEVICE_ID" shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -z "$current_pid" ]]; then
    process_exited=true
    printf 'PROCESS_EXITED_AFTER_PASS_ATTEMPT=%s\n' "$attempt" > "$EVIDENCE_DIR/process-exit.txt"
    break
  fi
  sleep 1
done
if [[ "$process_exited" != true ]]; then
  echo "Save-smoke process did not exit after reporting success." >&2
  exit 1
fi

adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-full.txt"
adb -s "$DEVICE_ID" shell dumpsys activity exit-info "$PACKAGE" > "$EVIDENCE_DIR/exit-info.txt" 2>&1
adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state.txt"
if grep -Eiq "Application Not Responding|ANR dialog|Process system isn't responding" "$EVIDENCE_DIR/window-state.txt"; then
  echo "Android emulator displayed an ANR dialog during save-smoke." >&2
  exit 1
fi
grep -Ei "eglCodecCommon:.*(ERROR|failed)|Failed to find ColorBuffer" "$EVIDENCE_DIR/app-logcat.txt" > "$EVIDENCE_DIR/renderer-teardown-warnings.txt" || true
if grep -Ei "FATAL EXCEPTION|Fatal signal|SIGSEGV|SIGABRT|SCRIPT ERROR:|ANR in $PACKAGE|Input dispatching timed out|E[[:space:]]+godot[[:space:]]*:" "$EVIDENCE_DIR/app-logcat.txt"; then
  echo "Android save-smoke app log contains a fatal, Godot engine/script, or ANR diagnostic." >&2
  exit 1
fi
exit_reason_line="$(grep -m1 "process=.*reason=" "$EVIDENCE_DIR/exit-info.txt" || true)"
if [[ -z "$exit_reason_line" ]]; then
  echo "Android exit-info did not record the save-smoke process termination." >&2
  exit 1
fi
printf "%s\\n" "$exit_reason_line" > "$EVIDENCE_DIR/exit-reason.txt"
if grep -Eiq "reason=.*(CRASH|ANR|NATIVE CRASH)" "$EVIDENCE_DIR/exit-reason.txt"; then
  echo "Android exit-info reports a crash or ANR termination." >&2
  exit 1
fi
if adb -s "$DEVICE_ID" shell pidof "$PACKAGE" | tr -d '\r' | grep -q '[0-9]'; then
  echo "Android save-smoke process unexpectedly restarted or remains alive." >&2
  exit 1
fi

printf 'ANDROID_SAVE_SMOKE_PACKAGE=%s\nANDROID_SAVE_SMOKE_APK=%s\nANDROID_SAVE_SMOKE_APP_PID=%s\nANDROID_SAVE_SMOKE_PROCESS_EXITED=true\nANDROID_SAVE_SMOKE_SUCCESS_MARKERS=true\nANDROID_SAVE_SMOKE_NO_FATAL_OR_ANR=true\nANDROID_SAVE_SMOKE_SHUTDOWN_MARKER=true\n' "$PACKAGE" "$APK_PATH" "$APP_PID" > "$EVIDENCE_DIR/result.txt"
echo "ANDROID ACTIVE-RUN SAVE SMOKE: PASS (default user:// save, Continue discovery, restore, replace, cleanup, app-level audio teardown, and Android process termination)"
trap - EXIT
