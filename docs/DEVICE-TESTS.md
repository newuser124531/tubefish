# Device acceptance

Use a supported ARM64 Sailfish OS 5.2 device in its ordinary user session. Record the RPM version, source commit, device OS, checks performed and unresolved failures. Keep Sailjail enabled throughout testing.

## Installation and launch

- Install or update through Harpoon. Verify `rpm -q harbour-tubefish` and the desktop identity `org.tubefish.TubeFish`. Cold launch must not show a blank window or startup diagnostic.
- Confirm that existing follows, history, playlists, downloads, settings and helper installations survive the upgrade. Test first launch with no tools provisioned.
- Verify the native URL-handler cache and generated D-Bus activation. Open supported links with TubeFish closed and running; test Android forwarding separately. No direct shell launch without Sailjail qualifies as a sandbox test.

## Interface and library

- Check portrait, landscape, notch/safe areas, light and dark ambience, long titles and loading, empty and error states. Compare editorial mode, wallpaper mode and all appearance scales against the design requirements. Restart and verify preferences.
- Open Home, Search, Library, Following and Settings. Verify the filter and search icons, no forced keyboard, explicit submission, filter Apply/Reset and provider switching without unsolicited query forwarding.
- Test channel/video/playlist navigation, direct actions, long-press selection, stable identities through sorting and filtering, select-all scope, confirmation and cancellation. Repeat across downloads, Following, playlists, history and queues. Check legacy data and new timestamps.
- Test playlist creation, Watch later, play/shuffle, queue reorder, bulk actions and download deletion. Verify that local changes do not silently alter remote collections.

## Media and tools

- Test representative public YouTube videos, supported PeerTube and other source streams, and local audio/video. Check quality, seek, captions, audio tracks, full screen, rotation, double-tap and comments expansion.
- Minimise, navigate, resume, replace and explicitly stop playback. Check cover, headset and lock-screen controls, interruption, Bluetooth, screen blanking and no orphaned audio after exit. Test autoplay enabled and disabled, hardware decoding, equalizer and SponsorBlock where supported.
- Download audio and video, verify automatic tool provisioning, format merging, progress, retry, low storage and offline playback. Test selected media folders and unwritable paths.

## Accounts and privacy

Use disposable accounts. Check YouTube sign-in cancellation, validation, successful save, cold-start restore or unlock, expiry, sign-out and failure handling. Record numeric storage error codes only. Verify that failed sign-out cannot restore a blocked session; retry removal. Test compatible PeerTube instance login, import and logout. Confirm ordinary search and playback remain account-free unless enabled. Exercise private viewing, history suppression and optional suggestions.

Test third-party cookie and tracker restrictions on the installed Gecko engine and distinguish them from native media requests. Do Not Track is not enforcement. Verify no access to another application's private browser profile and no plaintext persistent credential fallback. Inspect network requests without recording live credentials or media tokens.

## Sandbox and runtime diagnostics

Inspect the installed desktop file for the expected Sailjail permissions and confirm that icon and D-Bus activation use the same isolation. Inspect the helper process tree and bound sockets; all local media and helper listeners must be loopback-only. Review sandbox denials and relevant journal messages. Use the ordinary application entry points and review relevant journal denials; synthetic self-tests are not part of the installed application.

Redact tokens, cookies, private URLs and personal data in any diagnostic report. If native rendering, secure storage, provider support or another release gate fails, record the result and treat the affected feature as unqualified.
