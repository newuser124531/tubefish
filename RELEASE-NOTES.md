# TubeFish 0.5.6

- Fix shared-player ownership when returning from video B to the older video A.
  B remains in the mini-player; **Play this video** resumes A safely. Stale
  controls and delayed callbacks cannot change the newer video.
- Use the system ambience by default for new installations, theme colours and
  standard Silica action icons. Preserve saved appearance preferences.
- Improve touch sizes, press feedback and replay-button layout with large text.
- Include the revised Sailfish launcher icon at every density.
- Complete the pinned-source, file-by-file licensing audit; restore inherited
  renderer notices and bundle the required licence texts and provenance.

The user confirmed that the 0.5.6 candidate works well on device. Offline and
Qt Quick checks accompany the release. This RPM rebuilds runtime assets around
the unchanged verified 0.5.5 ARM64 executable; it is not a fresh native build.
Upgrade over the existing package to preserve data and settings.

Existing provider, remembered-session, optional-helper and Android browser
handoff limitations remain in [STATUS.md](docs/STATUS.md) and
[DEPENDENCY-REVIEW.md](docs/DEPENDENCY-REVIEW.md). Full Silica/Harbour compliance
and the lockscreen media widget are not certified by this release.
