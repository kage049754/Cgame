#!/usr/bin/env bash

# Emit a small success record in GitHub's check metadata as a fallback when
# external Actions artifact/log result hosts are unavailable.
android_save_smoke_emit_success_summary() {
  local package_name="$1"
  local apk_path="$2"
  local app_pid="$3"
  local exit_info_line="$4"
  local evidence_dir="$5"
  local summary_path="${GITHUB_STEP_SUMMARY:-}"
  local exit_reason="${exit_info_line#*reason=}"
  exit_reason="${exit_reason%%[[:space:]]*}"
  [[ -n "$exit_reason" ]] || exit_reason="unknown"

  printf 'ANDROID_SAVE_SMOKE_EXIT_REASON=%s\n' "$exit_reason" >> "$evidence_dir/result.txt"

  if [[ -n "$summary_path" ]]; then
    {
      echo '### Android active-run save smoke — PASS'
      echo
      echo "- Package: \`$package_name\`"
      echo "- APK: \`$apk_path\`"
      echo '- Save/replace/Continue marker: PASS'
      echo '- Cleanup marker: PASS'
      echo '- Audio-shutdown marker: PASS'
      echo "- Android process exit observed: PASS (PID \`$app_pid\`)"
      echo "- Android exit-info reason: \`$exit_reason\`"
      echo '- Fatal, Godot/script, and ANR log checks: no matches'
      echo '- Result source: guarded disposable-emulator smoke; no physical-device or power-loss claim'
    } >> "$summary_path"
  fi

  local annotation="PASS; save_replace_continue=PASS; cleanup=PASS; audio_shutdown=PASS; process_exited=true; exit_reason=$exit_reason; fatal_godot_script_anr=none"
  annotation="${annotation//%/%25}"
  annotation="${annotation//$'\r'/%0D}"
  annotation="${annotation//$'\n'/%0A}"
  echo "::notice title=Android active-run save smoke::$annotation"
}
