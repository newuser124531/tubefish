# TubeFish 0.5.7

- Choose **Sailfish** or **TubeFish original** icons in Settings → Appearance.
  Both are included in one package. A shared mapping keeps the same action
  consistent in menus, quick actions, the player, Library and Settings.
- Apply the selected Sailfish glyphs, including cloud downloads, users for
  Following, the filled Follow bell, plain CC and the scaled selection tick.
  Saved items retain their symbol. Source identity marks retain their colours.
- Keep three dots for actions and smaller three-bar handles for queue dragging.
  Rows lift into a floating preview with a destination marker and edge scrolling.
- Prevent Following and source/tab controls from clipping. Compact Search hides
  the per-row quick-action strip; all actions remain available under three dots.
- Preserve the player icon interface and verify live icon switching in playback
  controls and all five playback menu sections.
- Correct provenance classifications for preserved legacy raster variants without
  changing their bytes. Required third-party notices and licence texts remain.

The earlier shared-player ownership fix and revised launcher icon are retained.
Upgrade the existing package to preserve data and settings. Automated checks do
not replace the [phone checks](docs/TEST-BUILD.md) for this version. Build logs,
source and package hashes accompany the release.

Existing provider, remembered-session, optional-helper and Android browser
handoff limitations remain in [STATUS.md](docs/STATUS.md) and
[DEPENDENCY-REVIEW.md](docs/DEPENDENCY-REVIEW.md).
