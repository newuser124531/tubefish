# Device-tested candidate: 0.5.6-0.1.test1

The user confirmed this candidate works well on 13 December 2026. It is
superseded by stable 0.5.6-1, which includes the tested runtime changes and the
licensing audit corrections. The checklist below remains useful for regression
testing; the brief confirmation is not a completed per-case matrix.

## Changes

- Returning from video B to the older video A preserves B in the mini-player.
  A shows its thumbnail and **Play this video**. That action stops B and resumes A
  from its saved position. Controls and delayed timers on A cannot affect B.
- Ordinary pages use the system ambience by default for new or unconfigured
  installations. A saved plain-surface preference is preserved.
- Common action icons use Silica icons. Retained custom glyphs use Silica's
  monochrome tinting, including the actual ambience highlight colour.
- Shared controls respect the native minimum touch height, including compact
  mode. Headers and press feedback use the theme's colour roles.
- Video overlays retain dark scrims and readable light theme colours. Their
  ordinary buttons use Silica press handling; drag/seek areas remain specialised.
- The revised orange Sailfish launcher icon is included in every launcher size
  and in-app branding location, with template attribution.

## Install

Close TubeFish completely, download the test RPM to the phone's Downloads folder,
then run as the ordinary phone user:

```sh
devel-su rpm -Uvh "$HOME/Downloads/harbour-tubefish-0.5.6-0.1.test1.aarch64.rpm"
rpm -q harbour-tubefish
```

The second command must show `harbour-tubefish-0.5.6-0.1.test1.aarch64`.
The existing library, preferences and sandbox identity are retained. No helper
upgrade or account reconnection is required for this test.

## Device acceptance

1. **Exact reported sequence:** play A, browse to another video B and play it,
   then swipe back to A. A must show its thumbnail and **Play this video**; B
   must remain visible and correctly labelled in the mini-player. There must be
   no black player with A's controls appearing to control B. Mini-player pause
   must pause B; opening the mini-player must return to B without restarting it.
2. **Return to A:** tap **Play this video** on A. B must stop, A must resume near
   its last saved position, and picture, title, audio, seeking and quality choices
   must all belong to A. Repeat the sequence in both directions several times.
   Repeat with a downloaded video or HLS source if available.
3. **Ownership during gestures:** double-tap seek on A and immediately open B.
   B must not inherit an extra seek, speed/audio change or delayed video freeze.
   Also try going back while B is still loading.
4. **Minimise and lock:** while B plays, minimise, lock/unlock and reopen the app.
   Audio must remain coherent and the picture must return. Test cover/headset
   play/pause. A missing lockscreen media widget remains a separate unverified
   integration issue; this candidate does not claim to repair it.
5. **Theme:** select **Settings → Appearance → Surface → Wallpaper** if your saved
   preference was the old plain surface. Check Home, Search, Library, Settings
   and player menus with one light and one dark ambience. Text, icons, pressed
   states, disabled controls and video-overlay selections must stay readable.
   Confirm changing the ambience while TubeFish is open updates these colours.
6. **Accessibility and icon:** try compact density with small icons, then large
   text/icons in portrait and landscape. All actions must remain tappable and
   headers must fit the cutout. Check that the new launcher icon appears and
   standard action icons have no missing-image boxes.

Report the package version, device OS, which numbered checks passed, and the
exact sequence for any failure. Screenshots should hide account names and
private library entries. These checks are not marked passed until device feedback
is recorded.

## Build provenance and rollback

This trial rebuilds the RPM's QML, Python, icons and notices around the unchanged
verified 0.5.5 ARM64 executable. It is **not a new native compilation**. The
builder verifies the base RPM, permits only added leading licence comments in native sources and compares every
packaged file after rebuilding. `BUILD-PROVENANCE.json` identifies the source
commit and both the base-package and unchanged executable checksums. Existing
translation binaries are retained; new labels fall back to their source text.

The full native SDK workflow remains available. This trial does not establish full Silica, Harbour or lockscreen-widget qualification.

To revert, download the original 0.5.5 RPM from the existing release, close the app
and install it with `devel-su rpm -Uvh --oldpackage <original-rpm-path>`. This
candidate introduces no data-format migration.

Developers can reproduce the trial from a clean committed checkout with
`python3 tools/build-runtime-rpm.py <reviewed-0.5.5-rpm> <output-directory>`.
For the stable spec, add `--stable`; the original candidate is reproducible from
its original source commit.
