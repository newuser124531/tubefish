# TubeFish 0.5.5

- Remove the embedded sandbox self-test and launch-time extractor benchmark from the runtime backend.
- Retire obsolete phone probes, duplicate private-publishing scripts and historical design/implementation notes.
- Consolidate regression tests under `tests/`, use behaviour-based suite names and keep all test material out of the RPM.
- Refresh installation, operation, privacy, architecture, contribution and build documentation around the current application.
- Store opt-in proxy diagnostics in application-owned storage with owner-only permissions. Keep raw media errors out of normal system logs.
- Install the application licence and upstream provenance notice with the RPM.

The interface, cutout and appearance improvements from 0.5.4 are retained. Upgrade over the existing package to preserve data and settings.

Android AppSupport's direct Jolla Browser handoff remains unsupported. The 0.5.4 native-default workaround does not fix it; the restore command remains available. A general Android-to-Sailfish bridge is separate from TubeFish.

The release is checked by the offline suite, coverage gate, Qt Quick rendering tests, ARM64 SDK compilation and RPM-content verification. Existing account-persistence, provider and full device-acceptance limitations are recorded in `docs/STATUS.md`.

## Initial public release

This release retains the exact reviewed 0.5.5 aarch64 RPM and starts the public project with one anonymous source commit. The previous repository remains private as tubefish-private. Source/build materials, licence notices, checksums and review records accompany the release.

The user confirmed device testing of 0.5.5. Detailed scope and remaining limitations are recorded in docs/DEVICE-VALIDATION.md and docs/STATUS.md. The dependency review discloses unresolved exposure in the legacy optional FFmpeg distribution and qualification gaps for downloaded helpers and OS components. These findings are not represented as fixed.
