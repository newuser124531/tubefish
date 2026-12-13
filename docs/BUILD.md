# Build and release

## Toolchain

The release target is Sailfish OS 5.2 on aarch64 with Qt 5.6. The maintained workflow uses `ghcr.io/sailfishos-open/docker-sailfishos-builder-aarch64:5.2.0.15` and records the resolved image digest for each build. Use compatible C++, Qt Quick and JavaScript APIs.

## GitHub workflow

Run **Build Sailfish RPM** on the reviewed branch. The workflow has read-only repository permissions and never changes visibility or publishes a release.

It runs the offline suite and coverage gate, renders shared controls under Qt Quick, exports the exact commit into a clean build directory and compiles the RPM in the SDK. Native URL tests and a headless routing check run in the same SDK. The package check verifies identity, version, architecture, launcher, all tracked QML assets, each backend module, link-routing compatibility files and licence notices. Tests and development probes must not be installed.

The retained artifact contains the RPM, exact source archive, `SHA256SUMS`, `BUILD-COMMIT`, SDK image digest, package metadata, installed-file list, rendering captures and test/build logs. A failed required check fails the job. The rendering fixture is not full Silica or device qualification.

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

## Runtime-only rebuild

Version 0.5.6 retains the verified 0.5.5 ARM64 executable and rebuilds its runtime
files using `python3 tools/build-runtime-rpm.py --stable <reviewed-0.5.5-rpm> <output>`.
The builder verifies the base-package hash, the complete source inventory,
unchanged native-source bytes except added leading licence comments, package
identity, dependencies and every extracted payload file. It does not compile C++.
`BUILD-PROVENANCE.json` records this explicitly. The release source includes all
native sources and the ordinary SDK build path. Existing translation binaries
are retained; new labels fall back to English.

## Release verification

Before publishing, verify the successful job's exact commit and SDK digest, RPM metadata and checksum, installed application files, licence notices, and applicable device results. Use the reviewed build commit for the version tag. Never replace a published tag or RPM with different bytes.

A release contains the matching RPM, checksums and validation records. Make corresponding source available through the exact tagged GitHub archives or a separate source asset. Verify uploaded asset bytes before publication. Release notes must identify material limitations and distinguish automated checks from device results.

## Preparing a public repository

Review the complete source and all exposed history, branches, tags, release notes and assets. Current author metadata does not anonymise old commits. Preserve upstream copyright and licence notices; exclude private user data, developer experiments and unrelated build output.

If the private history contains identifying metadata or retired development artifacts, preserve it privately and initialise the public project from a reviewed source snapshot. Publish only reviewed release assets with matching source. Repository visibility changes are a separate publication step; routine builds and source cleanup must not change visibility.

## Source and licence review

- Version, release notes, known limitations and build commit agree; source and required licence notices are available to binary recipients as required by GPLv3.
