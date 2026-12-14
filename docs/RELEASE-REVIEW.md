# Release validation

## TubeFish 0.5.8

Released on 14 December 2026 after confirmation of normal operation on the
test device. The stable release uses the exact ARM64 RPM tested as 0.5.8-rc2;
existing rc2 installations already contain the released package. See the
[device validation record](DEVICE-VALIDATION.md) for the scope of the feedback.

The release tag and source archive identify build commit
`4f078a165e30517f5b397afd42089f47e5c94089`. Subsequent documentation commits record
phone feedback and update the repository's tracked-file inventory. The RPM and
its installed provenance remain tied to the original build.

The recorded build passed 487 Python tests and coverage, 84 logic checks,
10 UI-state checks, 52 Qt Quick checks, 162 native Qt 5.6/Silica layout configurations,
17 native page/component compilation checks and 16 native URL cases. Package
lint has zero errors and seven warnings for the SDK licence allowlist, timestamp
and intentionally identical icon exports. The existing application-library RPATH
warning remains. Full evidence and checksums accompany the release.

---

## Earlier reviews

These entries preserve the evidence and outstanding checks at the time of each
review. Later results are recorded above and in [device validation](DEVICE-VALIDATION.md).

### TubeFish 0.5.8-rc2 candidate

This candidate corrects the inverted bell-state mapping, moves More beside the
video title, measures Related rows independently of an undefined selection inset,
and gives Comments an explicit Show/Hide control. Related rows and balanced
primary actions are included in the native layout fixture.

A shared presentation controller moves the existing GStreamer and QtMultimedia
render items to the visible cover and restores their logical owner afterward.
It neither opens a second player nor changes media URLs. Ownership continues to
belong to the current page/mini-player while the visual parent changes. The video
decoder-freeze mechanism now follows cover visibility; muxed and QtMultimedia
paths retain their existing background behaviour.

52 desktop Qt Quick checks pass, including real item-parent transitions, source
preservation, cover commands, hidden-cover freezing and comments state. The
player-ownership checks include Pause while rendered on the cover. Native SDK
layout/component results and exact source/package hashes accompany the candidate.
Phone checks remain necessary for cross-window video rendering, local/HLS paths,
lock/unlock and the A/B playback regression. No successful phone result is claimed.

---

### TubeFish 0.5.8-rc1 candidate

This candidate corrects the button geometry failures reported on device in
0.5.7. Shared Silica-label measurement replaces TextMetrics sizing; complete
words, equal-height responsive groups and usable column widths are checked
across the named controls. Creator headings stack before overlapping. Media
thumbnail proportions are shared across browsing collections.

The offline suite, coverage gate, 84 logic checks, 10 UI-state checks and 42 Qt
Quick fixture checks pass. The expanded fixture exercises 81 text/icon/density/
width combinations; link tests activate an actual description anchor and verify
query preservation. The SDK job additionally runs the shared layout fixture
against real Silica and Qt 5.6. Exact native results and any remaining warnings
are recorded with the package, rather than inferred from the desktop fixture.

Silica remains the default icon style; the original set remains selectable.
Description text is escaped before anchors are inserted, and the existing
browser broker opens clicked web URLs explicitly without changing permissions.
Phone rendering, interaction and playback checks remain pending as listed in
[TEST-BUILD.md](TEST-BUILD.md). Earlier positive reports do not qualify this build.
The pinned provenance inventory is refreshed for all changed and new files.

---

### TubeFish 0.5.7

Reviewed on 13 December 2026. One package includes the selected Sailfish glyphs
and the preserved TubeFish original set, switched in Appearance. Shared action
mappings replace page-specific overrides. Following, source/tab layouts,
compact Search and queue drag handles address the reported layout problems.

The complete offline suite and coverage gate, 79 logic checks, 10 UI-state checks,
icon-choice/resource checks, player-ownership regression and 34 Qt Quick fixture
checks passed. Actual playback controls are instantiated and switched between
both styles, including all five menu sections. Qt fixtures use mock Silica and
cannot establish device decoder or complete native-theme behaviour.

The release workflow compiles the aarch64 executable with the pinned Sailfish
5.2 SDK, runs native URL-routing tests and verifies RPM contents. Its logs,
SDK digest, source commit and exact package/source hashes accompany the release.
Phone checks for this version remain listed in [TEST-BUILD.md](TEST-BUILD.md);
the earlier device confirmation must not be read as 0.5.7 qualification.

The pinned-source inventory is refreshed for all tracked files. The legacy
raster classification now distinguishes exact reproducible outputs from
preserved variants whose editable master is unrecorded. Existing raster bytes
are unchanged; the filled bell and thin filter are new project artwork. Native
Silica glyphs are referenced through the platform provider, not bundled.
Required licence texts and notices remain installed. Existing limitations remain
in STATUS.md and DEPENDENCY-REVIEW.md. Repository visibility is unchanged.

---

### TubeFish 0.5.6

Reviewed on 13 December 2026. This release promotes the device-tested
0.5.6-0.1.test1 playback, theme and icon changes as 0.5.6-1, with the necessary
licensing/provenance corrections. The user's brief confirmation and its limits
are recorded in [device validation](DEVICE-VALIDATION.md).

The complete offline suite and coverage gate, 79 logic checks, 10 UI-state checks,
playback-ownership regression and 13 Qt Quick fixture checks passed. The fixture
uses Qt 5.15 and mock Silica; it does not qualify every target-device rendering
path. There is no fresh native compilation: the runtime builder preserves the
verified 0.5.5 ARM64 executable, accepts only prepended licence comments in native
source, and verifies the extracted package against every staged file. Exact
package/source hashes, source commit and native-executable hash accompany the
release in SHA256SUMS and BUILD-PROVENANCE.json.

The [licensing audit](LICENSING-AUDIT.md) covers every tracked file against the
pinned sources. Copyright/modified-file notices, complete licence texts and
source provenance are installed. Existing limitations remain in STATUS.md and
DEPENDENCY-REVIEW.md. Author and committer remain the project username and
GitHub noreply address. No repository visibility change is required.

---

### TubeFish 0.5.5 public release

Reviewed on 13 December 2026. This public project starts from reviewed source with one anonymous initial commit. Earlier private history and development releases are retained separately.

#### Exact binary

| Field | Value |
| --- | --- |
| Package | `harbour-tubefish-0.5.5-1.2612130221.aarch64.rpm` |
| Size | 506007 bytes |
| SHA-256 | `5e0443ed5461f009347914035e01ca777f34253821bd0399957445d60def0a1d` |
| Target | Sailfish OS 5.2, aarch64, Qt 5.6 |
| SDK image digest | `sha256:3238a8434d0c678a3865ea38f2e55c78cca1d86e8deb9a07c0603cb314787008` |

The exact RPM is retained from the reviewed build. All 157 installed source/notice files checked against the corresponding build source matched. The executable is ARM64. Tests and development probes are excluded from the package; LICENSE and NOTICE are installed. The original build-source archive accompanies the release. Public-review and migration documentation was added after compilation without changing runtime files.

#### Personal-information review

The RPM header string fields and complete decompressed payload were scanned for identifying personal names, private addresses, credential patterns and unwanted build attribution. No matches were found in the checked categories. The reviewed source preserves upstream licence and copyright notices. The scan is a bounded inspection of the released bytes, not a claim about every possible information channel.

The fresh repository imports no old commits, tags or releases. Author and committer use `newuser124531` and `362872423+newuser124531@users.noreply.github.com`. The retained private archive must not be made public as part of this migration.

#### Validation and limitations

The build passed the complete offline suite and coverage gate, 12 Qt Quick rendering checks, 16 native URL cases, headless invalid-input routing, SDK compilation and RPM-file checks. Package lint recorded zero errors and three warnings for the timestamp/changelog and identical icon assets. The SDK also reports the existing unused application-library RPATH warning.

The user confirmed testing 0.5.5. See [device validation](DEVICE-VALIDATION.md) for the precise scope of that confirmation. Current functionality limits remain in [STATUS.md](STATUS.md): Android's direct Jolla Browser handoff is unsupported, and full provider and remembered-session qualification is incomplete.

The [dependency review](DEPENDENCY-REVIEW.md) records unresolved legacy FFmpeg and optional-helper qualification. Those findings are disclosed, not described as fixed. Publishing this source does not certify an installed phone's OS libraries or downloaded helper versions.
