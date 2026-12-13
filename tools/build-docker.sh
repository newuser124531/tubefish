#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

image=ghcr.io/sailfishos-open/docker-sailfishos-builder-aarch64:5.2.0.15

docker image inspect "$image" >/dev/null

if [[ -n $(git status --porcelain) ]]; then
    echo "Commit pending source changes before building."
    exit 1
fi

sh test.sh

work=$(mktemp -d "${TMPDIR:-/tmp}/tubefish-build.XXXXXXXX")

echo "Building in $work"
git archive HEAD | tar -xf - -C "$work"

docker run --rm --pull never \
    --platform linux/arm64 \
    -v "$work:/source" \
    "$image" \
    buildrpm -s harbour-tubefish.spec

version=$(awk '/^Version:/ {print $2; exit}' rpm/harbour-tubefish.spec)
rpm=$(find "$work/RPMS" -type f \
    -name "harbour-tubefish-$version-*.aarch64.rpm")

if [[ -z "$rpm" || "$rpm" == *$'\n'* ]]; then
    echo "Expected exactly one TubeFish RPM."
    exit 1
fi

out="$PWD/dist/$(git rev-parse --short HEAD)"
mkdir -p "$out"
cp "$rpm" "$out/"

(cd "$out" && shasum -a 256 "$(basename "$rpm")" > SHA256SUMS)
git rev-parse HEAD > "$out/BUILD-COMMIT"
printf '%s\n' "$out/$(basename "$rpm")" > dist/latest-rpm.txt.tmp
mv dist/latest-rpm.txt.tmp dist/latest-rpm.txt

echo "Built:"
cat dist/latest-rpm.txt
# Keep the build tree if any preceding step failed.
rm -rf "$work" || printf "Build succeeded; remove the retained build directory manually: %s\n" "$work" >&2
