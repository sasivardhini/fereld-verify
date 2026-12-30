#!/usr/bin/env bash
# The check is developed in sasivardhini/fereld, which ships it as `fereld verify-ai`.
# Copy its modules here. With --check, only report whether they differ.
# Usage: scripts/sync_from_fereld.sh PATH_TO_FERELD [--check]
set -euo pipefail
src="${1:?Usage: scripts/sync_from_fereld.sh PATH_TO_FERELD [--check]}"
cd "$(dirname "$0")/.."
status=0
while read -r from to; do
  if cmp -s "$src/$from" "$to"; then continue; fi
  if [ "${2:-}" = "--check" ]; then echo "$to differs from $from"; status=1; else cp "$src/$from" "$to"; echo "updated $to"; fi
done <<'FILES'
sdk/fereld/access_tests.py fereld_verify/access_tests.py
sdk/fereld/ai_reliability.py fereld_verify/ai_reliability.py
sdk/fereld/verify_cli.py fereld_verify/verify_cli.py
examples/ai-release-check/app.py fereld_verify/demo_assistant.py
examples/ai-release-check/app.py examples/app.py
examples/ai-release-check/ai-suite.yaml fereld_verify/demo_suite.yaml
examples/ai-release-check/ai-suite.yaml examples/ai-suite.yaml
examples/ai-release-check/access-suite.yaml examples/access-suite.yaml
FILES
exit "$status"
