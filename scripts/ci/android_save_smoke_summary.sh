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
  local exit_details=""
  local exit_reason_code="unknown"
  local exit_reason_name="unparsed"
  local exit_subreason_code="unparsed"
  local exit_subreason_name="unparsed"
  local exit_status="unparsed"

  local exit_info_regex='reason=([0-9]+)[[:space:]]+\(([^)]*)\)[[:space:]]+subreason=([0-9]+)[[:space:]]+\(([^)]*)\)[[:space:]]+status=(-?[0-9]+)'
  if [[ "$exit_info_line" =~ $exit_info_regex ]]; then
    exit_reason_code="${BASH_REMATCH[1]}"
    exit_reason_name="${BASH_REMATCH[2]}"
    exit_subreason_code="${BASH_REMATCH[3]}"
    exit_subreason_name="${BASH_REMATCH[4]}"
    exit_status="${BASH_REMATCH[5]}"
    exit_details="reason=$exit_reason_code ($exit_reason_name); subreason=$exit_subreason_code ($exit_subreason_name); status=$exit_status"
  else
    exit_details="reason=$exit_reason_name; subreason=$exit_subreason_name; status=$exit_status"
  fi

  printf 'ANDROID_SAVE_SMOKE_EXIT_INFO_REASON=%s\nANDROID_SAVE_SMOKE_EXIT_INFO_SUBREASON=%s\nANDROID_SAVE_SMOKE_EXIT_INFO_STATUS=%s\n' \
    "$exit_reason_code:$exit_reason_name" "$exit_subreason_code:$exit_subreason_name" "$exit_status" >> "$evidence_dir/result.txt"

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
      echo "- Android exit info: \`$exit_details\`"
      echo '- Fatal, Godot/script, and ANR log checks: no matches'
      echo '- Result source: guarded disposable-emulator smoke; no physical-device or power-loss claim'
    } >> "$summary_path"
  fi

  local annotation="PASS; save_replace_continue=PASS; cleanup=PASS; audio_shutdown=PASS; process_exited=true; android_exit_info=$exit_details; fatal_godot_script_anr=none"
  annotation="${annotation//%/%25}"
  annotation="${annotation//$'\r'/%0D}"
  annotation="${annotation//$'\n'/%0A}"
  echo "::notice title=Android active-run save smoke::$annotation"
}
