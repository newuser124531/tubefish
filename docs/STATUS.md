# Compatibility and known limitations

## Platform

TubeFish targets Sailfish OS 5.2 on ARM64 with Qt 5.6.3 and has been tested on the Jolla Phone 2026. Other architectures and OS versions are not supported release targets.

## Providers

| Source | Discovery and account support |
| --- | --- |
| YouTube | Video, channel and playlist search; optional account access and imports. |
| PeerTube | Public discovery through SepiaSearch or a selected instance; account access on compatible instances. |
| Dailymotion | Public video and channel discovery. |
| Internet Archive | Public search and compatible media playback. |
| Vimeo and other sites | Open a public video link where supported by the installed playback helper; no built-in account integration. |

Playback and downloads depend on the source, available formats and installed helpers. Provider restrictions, rate limits and changes to remote services can interrupt access.

## Accounts

Following and playlists are local collections. Following a creator does not change subscriptions on the remote service. Imports and saved published playlists may contain only retrieved items, rather than a complete remote collection.

Remembered YouTube sessions use Sailfish Secrets and can require device authentication. Use Unlock saved session or sign in again if automatic restoration fails. Errors do not trigger a persistent plaintext fallback. PeerTube sessions are held in memory. Independent persistent account profiles and full remote synchronisation are not available.

## Playback and interface

Hardware decoding is experimental and depends on the device and stream. Some inherited controls retain system sizing. Bulk selection applies to supported lists and loaded items.

## Links

Native applications can offer TubeFish for supported media domains; TubeFish asks before opening a received link. Description web links open in Jolla Browser.

Android AppSupport can open Jolla Browser directly, bypassing native default handlers. Copy the address into TubeFish Search when that happens. See [installation and link handling](INSTALLATION.md#android-links-and-native-browser-defaults).

## Privacy and helper maintenance

Private viewing limits new local records and optional account use; it does not make network requests anonymous. Sign-in browser protection applies to the isolated WebView, and SponsorBlock skips community-marked segments. See [privacy and data handling](PRIVACY.md).

The optional FFmpeg installer uses a legacy distribution with unresolved advisory exposure. Downloaded helpers and platform libraries have separate update paths; see [dependency maintenance](DEPENDENCY-REVIEW.md).
