# Building TubeFish

## Requirements

The release target is Sailfish OS 5.2.0.15 on aarch64 with Qt 5.6.3. Use compatible C++, Qt Quick and JavaScript APIs. The maintained SDK image is `ghcr.io/sailfishos-open/docker-sailfishos-builder-aarch64:5.2.0.15`.

## Build with an existing Docker image

From a clean, committed checkout, reuse the installed ARM64 image by its local ID:

```sh
sdk_image=sha256:3238a8434d0c678a3865ea38f2e55c78cca1d86e8deb9a07c0603cb314787008
docker image inspect "$sdk_image" >/dev/null &&
build_dir=$(mktemp -d "${TMPDIR:-/tmp}/tubefish-build.XXXXXXXX") &&
git archive HEAD | tar -xf - -C "$build_dir" &&
docker run --rm --pull=never --platform linux/arm64 \
    -v "$build_dir:/source" "$sdk_image" buildrpm -s harbour-tubefish.spec
```

The RPM is written beneath the exported build directory's `RPMS/` folder. The checkout remains separate from generated build files. Any additional SDK dependencies belong in the disposable container and should come from its configured official Jolla repositories with integrity checks enabled.

`tools/build-docker.sh` automates testing, clean source export and artifact collection when the same image is available under its configured tag. It verifies that the image is installed before starting and does not pull an image.

## Build with an installed Sailfish SDK

```sh
sh build.sh
```

The script uses a sibling shadow-build directory. Override `TARGET` for the matching local SDK target. `sh clean.sh` removes generated in-source build products.

## Automated checks

See [TESTING.md](../TESTING.md) for offline, rendering and device checks. The manual **Build Sailfish RPM** GitHub workflow also compiles against the ARM64 SDK, exercises Qt 5.6/Silica components and verifies installed package contents. It retains the RPM, matching source, checksums, SDK identity and logs without publishing a release.

## Source and release integrity

Run `python3 tools/audit-provenance.py` before building. Refresh the inventory against the pinned references after reviewing source changes, as described in [licensing and provenance](LICENSING-AUDIT.md). Preserve required copyright, licence and modification notices.

A release provides its RPM, corresponding source and checksums. Release metadata identifies the source used for compilation. If release documentation changes after compilation, the original build-source archive is supplied separately. Published tags and assets must retain their original bytes. Repository visibility is preserved during routine builds and releases.
