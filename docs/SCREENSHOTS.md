# Screenshots and walkthrough

These screenshots were supplied on 13 December 2026. They show TubeFish's interface with one Sailfish ambience and example preferences. Account names are covered with opaque rectangles in Settings and Accounts. The published PNGs have no embedded text metadata and retain the original dimensions. All pixels outside the two covered areas are preserved.

The project licence covers project contributions; displayed third-party thumbnails and service marks retain their owners' rights.

The images illustrate controls, not a completed test matrix. Search results, counts, account state and selected settings are examples; they may change. In particular, a visible Saved session label does not prove secure-session restoration after a restart. See [current support](STATUS.md), [device validation](DEVICE-VALIDATION.md) and the [user guide](USER-GUIDE.md).

## Search and sources

Open **Search**, tap the source button, select the provider, enter a query and press the magnifying glass. Use the result-type tabs for the options available from that provider. YouTube supports video, channel and playlist discovery. The filter icon opens supported video search filters.

| Video search | Playlist search | Source chooser |
| --- | --- | --- |
| <img src="screenshots/search-videos.png" width="220" alt="YouTube video results for a public trailer search"> | <img src="screenshots/search-playlists.png" width="220" alt="YouTube playlist results with creator names and collection actions"> | <img src="screenshots/video-source.png" width="220" alt="Discovery sources: YouTube, PeerTube, Dailymotion and Internet Archive"> |

Vimeo appears in Accounts as public access with no account integration. It is not one of the four search providers shown in the source chooser. Playback-helper support for an external link is separate from built-in discovery.

## Video actions

Open the **three-dot menu** beside a video. The sheet offers local saving, playlists, audio/video downloading, sharing, playback queue operations and supported creator actions. **Save to Watch later** keeps a reference; use **Download** for an offline file. **Follow** keeps a local creator entry. Close the sheet with its **×** button.

| Video action sheet | Another video's action sheet |
| --- | --- |
| <img src="screenshots/video-actions.png" width="250" alt="Video action sheet with save, download, share, queue, creator and watched-state controls"> | <img src="screenshots/video-actions-bbc.png" width="250" alt="The same action sheet for a different public trailer and creator"> |

## Library and downloads

Open **Library** for Downloads and Watch later, then Following, Playlists, History and both queues. **Downloads** separates **All**, **Video** and **Audio** items. Its **Download queue** row opens transfers; the filter icon controls list filtering and ordering. The **Playback queue** controls playing order and is separate from the transfer queue.

| Library | Downloads |
| --- | --- |
| <img src="screenshots/library.png" width="220" alt="Library overview with saved-media cards, collections, history and queues"> | <img src="screenshots/downloads.png" width="220" alt="Offline downloads and a separate entry for pending transfers"> |

## Settings and accounts

Tap the gear to open **Settings**. **Accounts** lists YouTube and PeerTube account options, followed by services with public access only. Public viewing requires no sign-in. The covered account name is personal information; the rest of each screenshot is unchanged.

| Settings | Accounts |
| --- | --- |
| <img src="screenshots/settings.png" width="220" alt="Settings sections with the personal account name covered"> | <img src="screenshots/accounts.png" width="220" alt="Account options with the personal YouTube name covered and the Saved state visible"> |

## Playback and appearance

Under **Settings → Playback**, choose quality, captions and gestures; configure queue autoplay, portrait fullscreen and audio. Hardware decoding is experimental and applies to the next video. Under **Settings → Appearance**, choose the surface, density, text size and icon size independently. The preview reflects the selected values. These screenshots do not establish defaults.

| Playback | Appearance |
| --- | --- |
| <img src="screenshots/playback.png" width="220" alt="Playback settings including experimental hardware decoding and volume boost"> | <img src="screenshots/appearance.png" width="220" alt="Appearance preview and independent layout and sizing preferences"> |

## Privacy controls

Open **Settings → Privacy** for private viewing, search suggestions, SponsorBlock, sign-in browser protection and content filters. Private viewing limits new automatic history/resume writes and optional account use, and suppresses new search-suggestion requests. During ordinary viewing, online suggestions send partial queries when enabled; turn that control off to disable them. Web protection covers the sign-in browser, and SponsorBlock skips marked segments. None of these controls guarantees network anonymity. See [privacy and data handling](PRIVACY.md).

<img src="screenshots/privacy.png" width="250" alt="Privacy settings with separate private-viewing and online-suggestion switches, SponsorBlock, web protection and content filtering">

## Preparing screenshots for publication

1. Prefer signed-out public browsing or a disposable demonstration account. Search for public, non-personal content. Close notifications before capturing.
2. Check every screen for account names, avatars, email addresses, private instance hosts, personal searches, history, playlist names, local paths and notification banners. The Settings account summary can reveal a name as well as the Accounts page.
3. Avoid capturing sign-in pages, session imports, cookie files, authentication callbacks, tokens or signed media URLs. Use public result pages and settings to illustrate the workflow instead.
4. Where redaction is needed, cover the entire value with an opaque rectangle. Export a flattened image, remove embedded metadata and inspect the exported copy at full size. Blur and translucent overlays can leave details readable.
5. Share only the inspected exports. Keep original captures and account data out of the repository, patches, archives and issue attachments. Verify the archive contents before publishing.

For a future screenshot set, a public video player, captions, the mini-player and an empty/demo playback queue would complement this gallery. Record the app version and OS build separately; never infer successful playback or session persistence from a still image.
