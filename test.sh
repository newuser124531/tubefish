#!/bin/sh
# Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: test.sh.
# Run source-only offline regressions; native rendering is a separate CI step.
cd "$(dirname "$0")" || exit 1
log=$(mktemp) || exit 1
trap 'rm -f "$log"' 0
status=0
for suite in tests/test_*.py; do
    if python3 "$suite" >"$log" 2>&1; then
        printf '%s: %s OK\n' "$(basename "$suite" .py)" "$(sed -n '/^Ran /p' "$log")"
    else
        cat "$log"
        status=1
    fi
done
if python3 tests/coverage_report.py --check >"$log" 2>&1; then
    tail -n 1 "$log"
else
    cat "$log"
    status=1
fi
if command -v node >/dev/null 2>&1; then
    node tests/qml_logic_test.js || status=1
    node tests/ui_state_test.js || status=1
    node tests/icon_choices_test.js || status=1
    node tests/playback_ownership_test.js || status=1
else
    echo 'Node.js is required for QML logic checks.' >&2
    status=1
fi
if [ "$status" -eq 0 ]; then
    echo 'ALL TESTS PASSED'
else
    echo 'TESTS FAILED' >&2
fi
exit "$status"
