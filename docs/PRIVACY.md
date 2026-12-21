# Privacy and data handling

## Account-free use and private viewing

TubeFish does not require an account for public search and playback. Connecting YouTube does not automatically enable authenticated media requests; the account-use switch controls this. Private viewing suspends the optional account and suppresses new automatic history and resume writes and new search-suggestion requests. It is not network anonymity and does not erase existing collections, downloads or history, or guarantee cancellation of operations already running. The Online search suggestions preference controls suggestions during ordinary viewing.

## Local data

The package is `harbour-tubefish`, with Sailjail identity `org.tubefish.TubeFish`. Application-owned data is stored beneath `~/.local/share/org.tubefish/TubeFish`; the corresponding application cache and configuration locations are used by native components. Local data includes preferences, follows, playlists, history, resume positions and download metadata. Media files may reside in user-selected shared media folders. Avoid including local data, session exports, signed stream URLs or credentials in backups or diagnostics unless the receiving location is trusted.

## Network access

Searches and playback send requests to the selected provider and its media infrastructure. Thumbnail and caption retrieval also contact relevant hosts. PeerTube global discovery uses `sepiasearch.org`; instance-specific discovery and creator feeds contact the selected or originating instance. Online suggestions, when enabled, send partial search terms to YouTube. SponsorBlock is optional and contacts its service for segment metadata. Playback-tool installation and updates contact upstream distribution services. Providers and network operators may see IP addresses, query terms, media identifiers and request metadata.

## Account sessions

YouTube sign-in uses an application-owned, temporary Gecko profile in the TubeFish sandbox. It does not read the stock browser's private cookie database. On explicit Connect, only scoped authentication data is considered for the session handoff, followed by account validation. The temporary profile is removed after the attempt. In-memory sessions are used for account operations; extractor calls that need a session may use temporary owner-only cookie files. These are removed after use. Advanced session-file import must be initiated by the user; the original export remains the user's responsibility.

Remembered sessions are stored via owner-only, device-lock-protected Sailfish Secrets requests. An update saves the replacement before changing which entry is restored. Automatic non-interactive restoration is attempted where a saved session exists. A locked secret may require explicit authentication. There is no persistent plaintext fallback. Sign out requests removal of both session entries and the legacy entries. Failed removal blocks restoration until resolved. Storage availability, session expiry or provider revocation can require fresh sign-in.

**Use account for search and playback** is off by default. If you opt in for a remembered session, TubeFish saves that choice and applies it after verifying the restored account. Private viewing suspends account use and signing out clears the saved choice.

PeerTube credentials are sent to the selected instance; its token is held in memory. Full remote synchronisation and multiple independent persistent profiles are not implemented.

## Web protection

The isolated YouTube sign-in WebView supports third-party cookie policy, Gecko tracking protection and Do Not Track preferences. These are on by default for new settings and apply on the next login. Essential first-party login cookies remain permitted. Do Not Track is a preference signal, not enforcement. Tracking-list availability and actual enforcement depend on the installed Gecko engine. If a legitimate sign-in fails because of a restriction, review that specific preference before retrying.

These controls do not cover all native HTTP requests, media extraction or playback. TubeFish does not currently implement a general-purpose ad blocker or native request-filtering engine. SponsorBlock provides optional community-defined segment skipping; it is not advertisement or network blocking.

## Permissions

| Permission | Purpose |
| --- | --- |
| Internet | Search, streams, thumbnails, account endpoints and helper downloads |
| Audio | Playback and system audio controls |
| Downloads, Music, Videos | Access to the corresponding shared media directories |
| Secrets | Store, restore and delete remembered sessions |
| WebView | Isolated interactive web sign-in |

The shared media permissions provide directory-level access, not just access to a single chosen file. Sailjail remains enabled.

## Diagnostics

Normal playback errors are shown in the player without copying raw GStreamer messages or signed media URLs into the system journal. Optional developer diagnostics are disabled by default. `TUBEFISH_DEBUG=1` enables them; the historical `YOUFISH_DEBUG` flag is also accepted. Proxy diagnostics are written to `proxy-debug.log` inside application-owned storage with owner-only permissions. Optional helper services may maintain their own logs.

Diagnostic output can include media identifiers or request details. Enable it only for a specific investigation, remove the local logs afterwards, and redact private data before sharing.

## Screenshots and documentation

Settings can show the connected account's name directly beneath Accounts; the Accounts page can show it again beside the YouTube session state. Review both before publishing. PeerTube origins, searches, local paths, history and collection names may also identify a user. Private viewing does not remove these details from an existing screen.

Use signed-out or demonstration content where possible. Cover personal values with opaque rectangles, flatten the export, remove embedded metadata and inspect the final file. Do not publish session files, login callbacks, tokens or signed media URLs. See the [contribution guide](../CONTRIBUTING.md#screenshots) for preparing documentation images.
