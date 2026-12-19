#!/usr/bin/env bash
set -Eeuo pipefail

PACKAGE="org.kage049754.blackjackrequiem"
DEVICE_ID="${ANDROID_SERIAL:-emulator-5554}"
APK_PATH="${APK_PATH:-build/BlackjackRequiem-active-run-save-smoke.apk}"
EVIDENCE_DIR="${EVIDENCE_DIR:-runtime-evidence/active-run-save-smoke}"
APP_PID=""
source "$(dirname "${BASH_SOURCE[0]}")/android_save_smoke_summary.sh"

mkdir -p "$EVIDENCE_DIR"

capture_failure() {
  local exit_code=$?
  local failed_command="$BASH_COMMAND"
  trap - EXIT
  if (( exit_code == 0 )); then
    return 0
  fi
  set +e
  printf 'ANDROID_SAVE_SMOKE_EXIT_CODE=%s\nFAILED_COMMAND=%s\nDEVICE_ID=%s\nAPP_PID=%s\n' "$exit_code" "$failed_command" "$DEVICE_ID" "$APP_PID" > "$EVIDENCE_DIR/failure.txt"
  adb devices -l > "$EVIDENCE_DIR/adb-devices.txt" 2>&1
  adb -s "$DEVICE_ID" get-state > "$EVIDENCE_DIR/device-state.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys window windows > "$EVIDENCE_DIR/window-state-failure.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys activity activities > "$EVIDENCE_DIR/activities-failure.txt" 2>&1
  adb -s "$DEVICE_ID" shell dumpsys activity exit-info "$PACKAGE" > "$EVIDENCE_DIR/exit-info-failure.txt" 2>&1
  if [[ -n "$APP_PID" ]]; then
    adb -s "$DEVICE_ID" logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat-failure.txt" 2>&1
  fi
  adb -s "$DEVICE_ID" logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-failure.txt" 2>&1
  {
    echo "Android save-smoke failure diagnostics (exit $exit_code)."
    cat "$EVIDENCE_DIR/failure.txt"
    for diagnostic in "$EVIDENCE_DIR/save-smoke-pass.txt" "$EVIDENCE_DIR/process-exit.txt" "$EVIDENCE_DIR/exit-info-failure.txt"; do
      if [[ -s "$diagnostic" ]]; then
        echo "--- $(basename "$diagnostic") ---"
        tail -n 12 "$diagnostic"
      fi
    done
    for diagnostic in "$EVIDENCE_DIR/app-logcat-failure.txt" "$EVIDENCE_DIR/logcat-failure.txt"; do
      if [[ -s "$diagnostic" ]]; then
        echo "--- $(basename "$diagnostic"): relevant tail ---"
        grep -Ei 'ACTIVE_RUN_RUNTIME_SMOKE|ACTIVE RUN RUNTIME SMOKE FAILED|Active run could not be saved|FATAL EXCEPTION|Fatal signal|SCRIPT ERROR|ANR in|SIGSEGV|SIGABRT|godot.*(ERROR|Error)' "$diagnostic" | tail -n 24
        tail -n 12 "$diagnostic"
      fi
    done
  } > "$EVIDENCE_DIR/failure-summary.txt"
  cat "$EVIDENCE_DIR/failure-summary.txt" >&2
  if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    cat "$EVIDENCE_DIR/failure-summary.txt" >> "$GITHUB_STEP_SUMMARY"
  fi
  local annotation
  annotation="$(tr '\n' ' ' < "$EVIDENCE_DIR/failure-summary.txt" | cut -c1-1800 | sed -e 's/%/%25/g' -e 's/\r/%0D/g')"
  echo "::error title=Android save-smoke diagnostics::$annotation"
  return 0
}
trap capture_failure EXIT

adb_call() {
  adb -s "$DEVICE_ID" "$@"
}

test -s "$APK_PATH"
adb wait-for-device

package_ready=false
for attempt in $(seq 1 180); do
  device_state="$(adb_call get-state 2>/dev/null || true)"
  boot_state="$(adb_call shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  package_state="$(adb_call shell service check package 2>/dev/null || true)"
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

# Match the normal emulator smoke's prelaunch landscape lock. A runtime-smoke
# APK shares the production package ID and must not trigger a Godot relaunch.
adb_call shell cmd window fixed-to-user-rotation -d 0 enabled > "$EVIDENCE_DIR/fixed-to-user-rotation-command.txt"
adb_call shell cmd window fixed-to-user-rotation -d 0 | tr -d '\r' > "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt"
grep -qx "enabled" "$EVIDENCE_DIR/fixed-to-user-rotation-readback.txt"
adb_call shell cmd window user-rotation -d 0 lock 1 > "$EVIDENCE_DIR/orientation-lock-command.txt"
orientation_ready=false
for attempt in $(seq 1 30); do
  adb_call shell dumpsys window > "$EVIDENCE_DIR/display-state-before-launch.txt"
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
  echo "Android emulator did not reach fixed landscape rotation before save-smoke launch." >&2
  grep -E "mFixedToUserRotation|mUserRotationMode|mUserRotation|mCurrentRotation|mRotation" "$EVIDENCE_DIR/display-state-before-launch.txt" >&2 || true
  exit 1
fi

adb_call install --no-streaming -r "$APK_PATH" 2>&1 | tee "$EVIDENCE_DIR/install.txt"
adb_call shell pm path "$PACKAGE" | tr -d '\r' > "$EVIDENCE_DIR/package-path-after-install.txt"
if ! grep -q '^package:' "$EVIDENCE_DIR/package-path-after-install.txt"; then
  echo "Installed save-smoke APK package path was not available." >&2
  exit 1
fi
# Wait out PackageManager asset-path changes before starting Godot; repeated
# initialization in one process is unsafe. Refuse if the installed path shifts.
sleep 5
adb_call shell pm path "$PACKAGE" | tr -d '\r' > "$EVIDENCE_DIR/package-path-before-launch.txt"
if ! cmp -s "$EVIDENCE_DIR/package-path-after-install.txt" "$EVIDENCE_DIR/package-path-before-launch.txt"; then
  echo "Android package path changed after save-smoke APK installation." >&2
  diff -u "$EVIDENCE_DIR/package-path-after-install.txt" "$EVIDENCE_DIR/package-path-before-launch.txt" >&2 || true
  exit 1
fi

# Destructive app-data clearing is permitted only on GitHub-hosted CI and only
# when adb identifies the target as an Android emulator. This rejects physical
# devices and non-CI/manual invocations before touching package data.
if [[ "${GITHUB_ACTIONS:-}" != "true" || "${RUNNER_ENVIRONMENT:-}" != "github-hosted" ]]; then
  echo "Refusing to clear app data outside a GitHub-hosted CI runner." >&2
  exit 1
fi
emulator_property="$(adb_call shell getprop ro.kernel.qemu | tr -d '\r')"
printf 'RO_KERNEL_QEMU=%s\nGITHUB_ACTIONS=%s\nRUNNER_ENVIRONMENT=%s\n' "$emulator_property" "$GITHUB_ACTIONS" "$RUNNER_ENVIRONMENT" > "$EVIDENCE_DIR/disposable-emulator-check.txt"
if [[ "$emulator_property" != "1" ]]; then
  echo "Refusing to clear app data: adb target does not identify as an Android emulator." >&2
  exit 1
fi
# The app-level smoke itself also refuses to mutate any pre-existing save/temp
# artifact; pm clear only starts this test with an empty disposable data slot.
adb_call shell pm clear "$PACKAGE" 2>&1 | tee "$EVIDENCE_DIR/clear-app-data.txt"
grep -q "Success" "$EVIDENCE_DIR/clear-app-data.txt"
adb_call shell am force-stop "$PACKAGE"
adb_call shell am start -n "$PACKAGE/com.godot.game.GodotApp" 2>&1 | tee "$EVIDENCE_DIR/launch.txt"

for attempt in $(seq 1 60); do
  APP_PID="$(adb_call shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -n "$APP_PID" ]]; then
    break
  fi
  sleep 2
done
if [[ -z "$APP_PID" ]]; then
  echo "Android active-run save-smoke process did not start." >&2
  exit 1
fi
printf '%s\n' "$APP_PID" > "$EVIDENCE_DIR/app-pid.txt"

smoke_passed=false
for attempt in $(seq 1 90); do
  adb_call logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
  if grep -q "ACTIVE_RUN_RUNTIME_SMOKE: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
    && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_CLEANUP: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
    && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_SHUTDOWN: PASS" "$EVIDENCE_DIR/app-logcat.txt"; then
    smoke_passed=true
    printf 'SAVE_SMOKE_PASS_ATTEMPT=%s\n' "$attempt" > "$EVIDENCE_DIR/save-smoke-pass.txt"
    break
  fi
  current_pid="$(adb_call shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -z "$current_pid" ]]; then
    sleep 2
    adb_call logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
    if grep -q "ACTIVE_RUN_RUNTIME_SMOKE: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
      && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_CLEANUP: PASS" "$EVIDENCE_DIR/app-logcat.txt" \
      && grep -q "ACTIVE_RUN_RUNTIME_SMOKE_SHUTDOWN: PASS" "$EVIDENCE_DIR/app-logcat.txt"; then
      smoke_passed=true
      printf 'SAVE_SMOKE_PASS_ATTEMPT=%s\nPROCESS_EXITED_BEFORE_POLL=true\n' "$attempt" > "$EVIDENCE_DIR/save-smoke-pass.txt"
      break
    fi
    echo "Save-smoke process exited before all success markers appeared." >&2
    exit 1
  fi
  if (( attempt == 1 || attempt % 15 == 0 )); then
    echo "Waiting for Android save/replace/Continue/cleanup/shutdown markers (attempt $attempt/90)."
  fi
  sleep 2
done
if [[ "$smoke_passed" != true ]]; then
  echo "Android save smoke did not emit all success markers within 180 seconds." >&2
  exit 1
fi

process_exited=false
for attempt in $(seq 1 30); do
  current_pid="$(adb_call shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)"
  if [[ -z "$current_pid" ]]; then
    process_exited=true
    printf 'PROCESS_EXITED_AFTER_PASS_ATTEMPT=%s\n' "$attempt" > "$EVIDENCE_DIR/process-exit.txt"
    break
  fi
  sleep 1
done
if [[ "$process_exited" != true ]]; then
  echo "Android save-smoke app did not exit after reporting success." >&2
  exit 1
fi

adb_call logcat -b all -d -v threadtime --pid="$APP_PID" > "$EVIDENCE_DIR/app-logcat.txt"
adb_call logcat -b all -d -v time > "$EVIDENCE_DIR/logcat-full.txt"
adb_call shell dumpsys activity exit-info "$PACKAGE" > "$EVIDENCE_DIR/exit-info.txt" 2>&1
adb_call shell dumpsys window windows > "$EVIDENCE_DIR/window-state.txt"
if grep -Eiq "Application Not Responding|ANR dialog|Process system isn't responding" "$EVIDENCE_DIR/window-state.txt"; then
  echo "Android emulator displayed an ANR dialog during the save smoke." >&2
  exit 1
fi
# Renderer teardown noise is retained separately; fail on fatal/app/Godot
# diagnostics rather than a broad match against every EGL ERROR line.
grep -Ei "eglCodecCommon:.*(ERROR|failed)|Failed to find ColorBuffer" "$EVIDENCE_DIR/app-logcat.txt" > "$EVIDENCE_DIR/renderer-teardown-warnings.txt" || true
if grep -Eiq "FATAL EXCEPTION|Fatal signal|SIGSEGV|SIGABRT|SCRIPT ERROR:|ANR in $PACKAGE|Input dispatching timed out|E[[:space:]]+godot[[:space:]]*:" "$EVIDENCE_DIR/app-logcat.txt"; then
  echo "Android save-smoke app log contains fatal, Godot/script, or ANR diagnostics." >&2
  exit 1
fi
exit_reason_line="$(grep -m1 'process=.*reason=' "$EVIDENCE_DIR/exit-info.txt" || true)"
if [[ -z "$exit_reason_line" ]]; then
  echo "Android exit-info did not record the save-smoke process termination." >&2
  exit 1
fi
printf '%s\n' "$exit_reason_line" > "$EVIDENCE_DIR/exit-reason.txt"
if grep -Eiq "reason=.*(CRASH|ANR|NATIVE CRASH)" "$EVIDENCE_DIR/exit-reason.txt"; then
  echo "Android exit-info reports a crash or ANR termination." >&2
  exit 1
fi
if adb_call shell pidof "$PACKAGE" | tr -d '\r' | grep -q '[0-9]'; then
  echo "Android save-smoke process unexpectedly restarted or remains alive." >&2
  exit 1
fi

printf 'ANDROID_SAVE_SMOKE_PACKAGE=%s\nANDROID_SAVE_SMOKE_APK=%s\nANDROID_SAVE_SMOKE_APP_PID=%s\nANDROID_SAVE_SMOKE_PROCESS_EXITED=true\nANDROID_SAVE_SMOKE_SUCCESS_MARKERS=true\nANDROID_SAVE_SMOKE_NO_FATAL_OR_ANR=true\n' "$PACKAGE" "$APK_PATH" "$APP_PID" > "$EVIDENCE_DIR/result.txt"
android_save_smoke_emit_success_summary "$PACKAGE" "$APK_PATH" "$APP_PID" "$exit_reason_line" "$EVIDENCE_DIR" || echo "Could not emit optional Android save-smoke success summary." >&2
echo "ANDROID ACTIVE-RUN SAVE SMOKE: PASS (default user:// save, replace, Continue, cleanup, audio shutdown, and process exit)"
trap - EXIT
