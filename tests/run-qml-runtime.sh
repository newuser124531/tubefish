#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
runner=${TUBEFISH_QMLTESTRUNNER:-/usr/lib/qt5/bin/qmltestrunner}
test -x "$runner"
xvfb-run -a -s '-screen 0 1024x768x24' \
    env -u QT_QUICK_BACKEND LIBGL_ALWAYS_SOFTWARE=1 QT_QPA_PLATFORM=xcb \
    "$runner" -input tests/artwork-runtime \
    -import "$PWD/tests/artwork-runtime/imports"
