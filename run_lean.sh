#!/usr/bin/env bash
# Builds the Lean 4 + Mathlib part (pinned in lean/). First run downloads Mathlib's cache (several GB); needs elan.
set -euo pipefail
cd "$(dirname "$0")/lean"
lake exe cache get || true
lake build
lake env lean AxiomsCheck.lean
if grep -nE "sorry|native_decide|admit" ErdosNicolas.lean; then echo "FORBIDDEN TOKEN"; exit 1; else echo "no sorry / native_decide / admit"; fi
