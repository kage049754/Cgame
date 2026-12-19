#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/android_save_smoke_summary.sh"

temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT
summary_path="$temp_dir/step-summary.md"
evidence_dir="$temp_dir/evidence"
mkdir -p "$evidence_dir"
: > "$evidence_dir/result.txt"
export GITHUB_STEP_SUMMARY="$summary_path"

annotation="$(android_save_smoke_emit_success_summary \
  org.kage049754.blackjackrequiem \
  build/BlackjackRequiem-active-run-save-smoke.apk \
  7314 \
  'process=blackjackrequiem pid=7314 reason=2 (SIGNALED) subreason=0 (UNKNOWN) status=9 importance=100' \
  "$evidence_dir")"

grep -q '^### Android active-run save smoke — PASS$' "$summary_path"
grep -q 'Save/replace/Continue marker: PASS' "$summary_path"
grep -q 'Cleanup marker: PASS' "$summary_path"
grep -q 'Audio-shutdown marker: PASS' "$summary_path"
grep -q 'Android process exit observed: PASS' "$summary_path"
grep -q 'Android exit info: `reason=2 (SIGNALED); subreason=0 (UNKNOWN); status=9`' "$summary_path"
grep -q 'Fatal, Godot/script, and ANR log checks: no matches' "$summary_path"
grep -q 'no physical-device or power-loss claim' "$summary_path"
grep -q 'ANDROID_SAVE_SMOKE_EXIT_INFO_REASON=2:SIGNALED' "$evidence_dir/result.txt"
grep -q 'ANDROID_SAVE_SMOKE_EXIT_INFO_SUBREASON=0:UNKNOWN' "$evidence_dir/result.txt"
grep -q '^ANDROID_SAVE_SMOKE_EXIT_INFO_STATUS=9$' "$evidence_dir/result.txt"
[[ "$annotation" == *"::notice title=Android active-run save smoke::"* ]]
[[ "$annotation" == *"android_exit_info=reason=2 (SIGNALED); subreason=0 (UNKNOWN); status=9"* ]]
[[ "$annotation" == *"fatal_godot_script_anr=none"* ]]

escaped_annotation="$(android_save_smoke_emit_success_summary \
  org.kage049754.blackjackrequiem \
  build/BlackjackRequiem-active-run-save-smoke.apk \
  7314 \
  'process=blackjackrequiem pid=7314 reason=1 (EXIT_SELF%25) subreason=0 (UNKNOWN) status=0' \
  "$evidence_dir")"
[[ "$escaped_annotation" == *"EXIT_SELF%2525"* ]]

printf '%s\n' "Android save-smoke success metadata tests: PASS"
