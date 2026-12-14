# Supported features and limitations

## Platform

TubeFish targets Sailfish OS 5.2 on ARM64 with Qt 5.6. Version 0.5.8 was confirmed working on a Jolla Phone (2026) before stable publication. Other architectures and OS versions have not been qualified.

The [device validation record](DEVICE-VALIDATION.md) documents feedback and its scope. The exact OS build and a complete feature-by-feature acceptance matrix were not supplied.

## Links

Native applications can offer TubeFish for registered media domains; TubeFish asks before opening a received link. Description web links open in Jolla Browser.

Android AppSupport can call Jolla Browser directly, bypassing native HTTP/HTTPS defaults. TubeFish's optional native-default router does not intercept that handoff. Copy and paste the link into Search instead. Setup and restoration are described in [installation](INSTALLATION.md#android-links-and-native-browser-defaults).

## Providers and accounts

Public YouTube, PeerTube, Dailymotion and Internet Archive operations depend on provider availability and compatible formats. Vimeo and additional extraction sources depend on the installed helper. Not every provider implements the same discovery, account or collection operations.

YouTube remembered-session save, unlock, restore and deletion use Sailfish Secrets. End-to-end device validation remains incomplete, so successful restoration cannot be assumed from a Saved label alone. Errors are reported without a persistent plaintext fallback. PeerTube sessions are held in memory. Independent persistent account profiles and full remote synchronisation are not implemented.

## Privacy and controls

Web protection settings affect the isolated sign-in browser, not every native media request. Do Not Track is a preference signal. SponsorBlock skips community-marked segments; a general native ad/request blocker is not implemented. Private viewing suppresses relevant new local history and account use, not network visibility.

Some inherited controls retain system sizing. Bulk selection applies to supported lists and loaded items. Hardware decoding is optional and device-dependent. See the [user guide](USER-GUIDE.md), [privacy](PRIVACY.md) and [device checklist](DEVICE-TESTS.md) for operational details.

## Dependency maintenance

The optional FFmpeg installer uses a legacy distribution with unresolved advisory exposure. Downloaded helpers and OS libraries need separate version-specific review; see [dependency review](DEPENDENCY-REVIEW.md).
