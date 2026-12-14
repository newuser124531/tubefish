# Build and release

## Toolchain

The release target is Sailfish OS 5.2 on aarch64 with Qt 5.6. The maintained workflow uses `ghcr.io/sailfishos-open/docker-sailfishos-builder-aarch64:5.2.0.15` and records the resolved image digest for each build. Use compatible C++, Qt Quick and JavaScript APIs.

## GitHub workflow

Run the manual **Build Sailfish RPM** workflow on the reviewed branch. It has read-only repository permissions and does not publish releases.

The workflow checks file provenance, runs the offline suite and coverage gate, renders shared controls under Qt Quick, exports the exact commit into a clean build directory and compiles the RPM in the SDK. It also runs native URL tests, a headless routing check, and layout and component checks against Qt 5.6 and Silica. Package verification covers identity, version, architecture, launcher, tracked QML assets, backend modules, link-routing files and licence notices. Tests and development probes are excluded from the RPM.

The retained artifact contains the RPM, exact source archive, `SHA256SUMS`, `BUILD-COMMIT`, SDK image digest, package metadata, installed-file list, rendering captures and test/build logs. Required checks must pass before the job succeeds. Desktop rendering uses a minimal theme fixture; SDK checks use the target Qt and Silica components. Neither replaces [device acceptance](DEVICE-TESTS.md).

## Local builds

```sh
sh build.sh
```

This uses an installed Sailfish SDK in a sibling shadow-build directory. Override `TARGET` for the matching local SDK target. `sh clean.sh` removes generated in-source build products.

For an isolated Docker build from a clean committed checkout:

```sh
docker pull ghcr.io/sailfishos-open/docker-sailfishos-builder-aarch64:5.2.0.15
bash tools/build-docker.sh
```

The Docker helper runs offline tests, archives `HEAD`, builds in a temporary directory and records the RPM and provenance under `dist/<commit>/`. It does not publish. The GitHub workflow supplies the complete release validation.

## Release verification

1. Confirm the successful workflow's exact commit and SDK digest. Review test results, package metadata, installed files, licence notices and unresolved warnings.
2. Complete the applicable device checks and record results in [device validation](DEVICE-VALIDATION.md). Keep limitations current in [STATUS.md](STATUS.md) and the [dependency review](DEPENDENCY-REVIEW.md).
3. Tag the reviewed build commit. Publish the matching RPM, exact source archive, checksums and validation records. Update release notes with user-visible changes and upgrade information.
4. Download the uploaded assets and verify their bytes before publishing the release. Never replace a published tag or RPM with different content.

Promoting an unchanged release candidate preserves its RPM and build source. Later documentation commits may record device feedback without changing the build tag. The [release validation record](RELEASE-REVIEW.md) identifies the package, source and evidence for each release.

## Source and licence review

Run `python3 tools/audit-provenance.py` before building. After reviewing source changes, refresh the inventory against the pinned references as described in the [licensing audit](LICENSING-AUDIT.md). Preserve required copyright, licence and modification notices.

Provide corresponding source and required licence notices to binary recipients under the applicable licence terms. Review release assets for credentials, personal data and unrelated build output. Routine builds and releases must preserve repository visibility. The initial public-source migration is documented in [MIGRATION.md](MIGRATION.md).

## Historical runtime-only package

Version 0.5.6 used `tools/build-runtime-rpm.py` to retain the verified 0.5.5 ARM64 executable while repackaging runtime files. That builder checks the base-package hash, complete source inventory, native sources, package identity, dependencies and extracted payload. It accepts only leading licence-comment changes in native sources and does not compile C++. Its `BUILD-PROVENANCE.json` records this distinction. Existing translation binaries were retained, with new labels falling back to English.

Current releases use the full SDK build described above.
