# TubeFish 0.5.5 public release review

Reviewed on 13 December 2026. This public project starts from reviewed source with one anonymous initial commit. Earlier private history and development releases are retained separately.

## Exact binary

| Field | Value |
| --- | --- |
| Package | `harbour-tubefish-0.5.5-1.2612130221.aarch64.rpm` |
| Size | 506007 bytes |
| SHA-256 | `5e0443ed5461f009347914035e01ca777f34253821bd0399957445d60def0a1d` |
| Target | Sailfish OS 5.2, aarch64, Qt 5.6 |
| SDK image digest | `sha256:3238a8434d0c678a3865ea38f2e55c78cca1d86e8deb9a07c0603cb314787008` |

The exact RPM is retained from the reviewed build. All 157 installed source/notice files checked against the corresponding build source matched. The executable is ARM64. Tests and development probes are excluded from the package; LICENSE and NOTICE are installed. The original build-source archive accompanies the release. Public-review and migration documentation was added after compilation without changing runtime files.

## Personal-information review

The RPM header string fields and complete decompressed payload were scanned for identifying personal names, private addresses, credential patterns and unwanted build attribution. No matches were found in the checked categories. The reviewed source preserves upstream licence and copyright notices. The scan is a bounded inspection of the released bytes, not a claim about every possible information channel.

The fresh repository imports no old commits, tags or releases. Author and committer use `newuser124531` and `362872423+newuser124531@users.noreply.github.com`. The retained private archive must not be made public as part of this migration.

## Validation and limitations

The build passed the complete offline suite and coverage gate, 12 Qt Quick rendering checks, 16 native URL cases, headless invalid-input routing, SDK compilation and RPM-file checks. Package lint recorded zero errors and three warnings for the timestamp/changelog and identical icon assets. The SDK also reports the existing unused application-library RPATH warning.

The user confirmed testing 0.5.5. See [device validation](DEVICE-VALIDATION.md) for the precise scope of that confirmation. Current functionality limits remain in [STATUS.md](STATUS.md): Android's direct Jolla Browser handoff is unsupported, and full provider and remembered-session qualification is incomplete.

The [dependency review](DEPENDENCY-REVIEW.md) records unresolved legacy FFmpeg and optional-helper qualification. Those findings are disclosed, not described as fixed. Publishing this source does not certify an installed phone's OS libraries or downloaded helper versions.
