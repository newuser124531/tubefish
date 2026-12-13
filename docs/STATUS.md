# Current support and limitations

## Platform

TubeFish targets Sailfish OS 5.2 on ARM64 with Qt 5.6. The user has confirmed operation on the Jolla Phone (2026), including the revised interface, cutout handling, appearance controls and native link prompts. This is feature feedback, not a record that every device-acceptance item has passed.

The thumbnail shader layers associated with the reported 0.5.2 interface restart were removed in 0.5.3 and remain absent. Subsequent user feedback reports normal operation. The exact original compositor failure was not independently reproduced.

The user subsequently confirmed testing 0.5.5 and reported that the 0.5.6 candidate works well; the exact OS build and feature-by-feature matrix were not supplied. See [device validation](DEVICE-VALIDATION.md).

## Links

Native applications can offer TubeFish for registered media domains; TubeFish then asks before opening a received link. Cold and running-app delivery should both be checked after packaging or permission changes.

Android AppSupport has been observed calling `org.sailfishos.browser.ui.openUrl` at `/ui` directly. This bypasses native HTTP/HTTPS defaults. The optional router shipped in 0.5.4 does not intercept that handoff. Its restore command is documented in [installation](INSTALLATION.md). A general Android-to-Sailfish bridge is a separate project and is not included in TubeFish.

## Providers and accounts

Public YouTube, PeerTube, Dailymotion and Internet Archive operations depend on provider availability and compatible formats. Vimeo and additional extraction sources depend on the installed helper. Not every provider implements the same discovery, account or collection operations.

YouTube remembered-session save, unlock, restore and deletion use Sailfish Secrets but do not yet have a complete successful device-qualification record. Failure must remain visible; there is no persistent plaintext fallback. PeerTube sessions are held in memory. Independent persistent account profiles and full remote synchronisation are not implemented.

## Privacy and controls

Web protection settings affect the isolated sign-in browser, not every native media request. Do Not Track is a preference signal. SponsorBlock skips community-marked segments; a general native ad/request blocker is not implemented. Private viewing suppresses relevant new local history and account use, not network visibility.

Some inherited controls retain system sizing. Bulk selection applies to supported lists and loaded items. Hardware decoding is optional and device-dependent. See the [user guide](USER-GUIDE.md), [privacy](PRIVACY.md) and [device checklist](DEVICE-TESTS.md) for operational details.

## Dependency maintenance

The optional FFmpeg installer uses a legacy distribution with unresolved advisory exposure. Downloaded helpers and OS libraries need separate version-specific review; see [dependency review](DEPENDENCY-REVIEW.md).
