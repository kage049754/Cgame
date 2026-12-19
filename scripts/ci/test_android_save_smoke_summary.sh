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
  'process=blackjackrequiem pid=7314 reason=USER_REQUESTED%25 subreason=0' \
  "$evidence_dir")"

grep -q '^### Android active-run save smoke — PASS$' "$summary_path"
grep -q 'Save/replace/Continue marker: PASS' "$summary_path"
grep -q 'Cleanup marker: PASS' "$summary_path"
grep -q 'Audio-shutdown marker: PASS' "$summary_path"
grep -q 'Android process exit observed: PASS' "$summary_path"
grep -q 'Android exit-info reason: `USER_REQUESTED%25`' "$summary_path"
grep -q 'Fatal, Godot/script, and ANR log checks: no matches' "$summary_path"
grep -q 'no physical-device or power-loss claim' "$summary_path"
grep -q 'ANDROID_SAVE_SMOKE_EXIT_REASON=USER_REQUESTED%25' "$evidence_dir/result.txt"
[[ "$annotation" == *"::notice title=Android active-run save smoke::"* ]]
[[ "$annotation" == *"exit_reason=USER_REQUESTED%2525"* ]]
[[ "$annotation" == *"fatal_godot_script_anr=none"* ]]

printf '%s\n' "Android save-smoke success metadata tests: PASS"
