# User guide

## Start here

1. Open **Search**, choose the source button below the search field, enter a term and press the magnifying glass.
2. Select **Videos**, **Channels** or **Playlists** where the source supports them. Tap a video to play it; use its three-dot menu for more actions.
3. Save something with **Save to Watch later**, or choose **Download** for an offline copy. Watch later stores a library entry; it does not download the media.
4. Open **Library** to find saved items, downloads, Following, history and queues. Use the gear for **Settings**.

Public viewing needs no account. The [illustrated walkthrough](SCREENSHOTS.md) shows the main tasks and settings.

## Navigation

The main tabs are Home, Search and Library. Home provides recent media and shortcuts; Following is available from Home and Library. The gear opens Settings, including Accounts. The mini-player remains above the navigation area when supported playback is minimised.

## Find and follow media

Enter a search term or paste a media link in Search and press the search button. Choose the provider explicitly. YouTube offers Videos, Channels and Playlists; the other providers expose the search types implemented for that service. YouTube video search provides sorting, date and duration filters. Tap a selector to change its value, then Apply to submit the updated search; closing the panel discards changes. When **Settings → Privacy → Hide Shorts** is off, the **Show** selector also offers **All videos** or **Shorts only**. The default provider can be changed in Sources.

Follow a supported channel directly from its result or creator page. A solid bell means Following; a hollow bell means not following. Following is a local creator directory and does not change subscriptions on the remote account. PeerTube follows retain the originating server. Use channel pages to browse available uploads and published playlists.

The source chooser lists YouTube, PeerTube, Dailymotion and Internet Archive. Vimeo is listed under Accounts as public access with no account integration; that does not make it a selectable search source. Extraction of other supported links depends on the installed playback helper.

| Search results | Discovery preferences |
| --- | --- |
| <img src="screenshots/search-videos.png" width="220" alt="YouTube video search with source button, type tabs and three-dot menus"> | <img src="screenshots/sources.png" width="220" alt="Default discovery provider and PeerTube search-server settings"> |

## Video actions

Tap a video's **three-dot menu** to open its action sheet. Available actions depend on the provider, item information, queue state and private-viewing mode.

| Action | Result |
| --- | --- |
| Save to Watch later | Save a local reference for later viewing; media remains online. |
| Add to playlist | Choose or create a local collection. |
| Download / Download audio | Request an offline video or audio file. |
| Add to queue / Play next | Append to the playback queue or place the item next. |
| Playback queue | Open the current playback order. |
| Share / Copy link / Open link | Use the system sharing interface, copy the URL or hand it to the system URL handler. |
| Follow / View channel / Channel playlists | Keep a local creator entry or browse supported channel content. |
| Video details | Open the video information page where supported. |
| Mark as watched | Update the local watched state; the label changes to Mark as unwatched when appropriate. |

Saving to Watch later, adding to a playlist, downloading and queueing are separate operations. Following does not subscribe the remote account. See the [action-sheet screenshots](SCREENSHOTS.md#video-actions) for examples.

## Playback

Open a video to play it. The player provides transport controls, quality, captions and available audio tracks. Captions depend on tracks provided by the source. Fullscreen and double-tap seeking are configurable. The queue controls playback order; disabling autoplay prevents automatic advancement.

Minimise playback to continue browsing with the mini-player. In the app switcher, the cover shows the current video with play/pause and Stop controls.

Use **Show more** to expand the description. Underlined web links open their exact address in Jolla Browser, including when TubeFish is configured as a system link handler. Use **Show** or **Hide** beside Comments to expand or collapse the comments section where supported.

Hardware decoding is experimental. If a stream is unavailable, try another supported quality or source; not all formats are playable.

## Library

- **Watch later:** keep video references using **Save to Watch later**, shown with a star.
- **Playlists:** create collections, add videos, play all, shuffle or remove entries. Published YouTube playlists can be saved as local mirrors; operations may cover only retrieved items (up to 200 per retrieved collection), not an entire remote collection.
- **Downloads:** manage media available offline. Select audio or video where supported. Video downloads may require merging by ffmpeg. The download queue records pending or interrupted transfers; retry an interrupted transfer when required.
- **History:** browse recorded viewing activity and resume positions. Private viewing suppresses new automatic history and resume records.
- **Queues:** add media to playback or download queues and use Play next where available. Reorder the playback queue by dragging a row's three-line handle; the preview and drop marker show its destination. Drag near an edge to scroll.

On supported media lists, long-press an item to enter multi-selection. Tap additional rows, then use the contextual action bar. Select-all applies to loaded items. Destructive operations require confirmation. Search multi-selection currently covers video results; not every channel or playlist result type supports bulk actions. Downloads, Following and Playlists provide date/name sorting in either direction and relevant filters. Older items without recorded dates retain their relative order.

| Following | Downloaded media |
| --- | --- |
| <img src="screenshots/following.png" width="220" alt="Followed creators with channel discovery and import controls"> | <img src="screenshots/downloads.png" width="220" alt="Downloads with All, Video and Audio tabs and a separate transfer queue"> |

The **Download queue** shows transfers; **Downloads** lists offline items. Use **All**, **Video** or **Audio** to narrow that list, or the filter icon for name filtering and ordering. Change the storage folder under **Settings → Downloads → Folder**. The default is the app folder; a selected shared folder or SD card must be writable. **Reset to app folder** returns to the default location for subsequent downloads.

| Playlists | Reordering the playback queue |
| --- | --- |
| <img src="screenshots/playlists.png" width="220" alt="Playlist library with creation and import controls"> | <img src="screenshots/queue-drag.png" width="220" alt="Moving a queued video with the three-line drag handle and floating preview"> |

## Accounts

Public viewing is the default. Under Settings → Accounts, choose YouTube or PeerTube.

**YouTube:** start the isolated sign-in browser, complete authentication on the provider's website, then tap Connect. TubeFish validates the session. Stay signed in requests encrypted storage; confirm successful saving before closing the app. If automatic restoration requires device authentication, use Unlock saved session. An advanced session-file import is available; treat such files as credentials. This is not official Google OAuth. Browser restrictions, session expiry or encrypted storage errors may prevent connection or restoration. Import follows and playlists into the local library as needed. Switching YouTube identity within a connected session is not independent multi-account profile management.

**PeerTube:** enter the public HTTPS origin of the server where the account exists, then sign in with supported credentials. Follow import is available on compatible instances. External identity providers and two-factor sign-in are not supported by this flow; sessions are held in memory.

Remembered YouTube sessions remain subject to the limitations in [compatibility and known limitations](STATUS.md#accounts). If saving or restoring fails, reconnect from Accounts and note the displayed error before reporting it.

## Preferences

Open the gear, then select the relevant Settings section.

| Section | Controls and scope |
| --- | --- |
| Appearance | Silica (default) or TubeFish original icons; Wallpaper or Plain background; Compact, Balanced or Comfortable density; independent Small, Medium or Large text and icon sizes. The preview reflects these choices. Some inherited controls retain system sizing. |
| Playback | Preferred quality, caption language, double-tap seeking, queue autoplay, hardware decoding, portrait fullscreen, equalizer and volume boost. Available streams and captions depend on the source. Hardware decoding is experimental and applies to the next video. |
| Downloads | Choose a writable media folder or reset to the app folder. |
| Sources | Choose the default discovery provider and configure PeerTube discovery. |
| Privacy | Private viewing, online search suggestions, SponsorBlock, sign-in web protection, Hide Shorts, Hide watched videos and the watch-history limit. |
| Link handling | Open a copied link and view native routing setup and restoration commands. Android direct browser handoffs remain limited; see [installation](INSTALLATION.md). |
| About and tools | App version and playback-tool management. |

| Playback preferences | Appearance preferences |
| --- | --- |
| <img src="screenshots/playback.png" width="220" alt="Playback controls for quality, captions, gestures, autoplay, decoding and audio"> | <img src="screenshots/appearance.png" width="220" alt="Independent surface, density, text-size and icon-size choices"> |

To reduce automatic local viewing records, enable **Settings → Privacy → Private viewing session**. This also suppresses new search-suggestion requests. To disable suggestions during ordinary viewing, turn off **Online search suggestions**. Private viewing suspends optional account use and new automatic history/resume writes; it does not make network requests anonymous or delete existing data. Web protection covers the isolated sign-in browser. SponsorBlock skips marked segments rather than filtering all network advertising. See [privacy](PRIVACY.md) for the full scope and [the privacy screenshot](SCREENSHOTS.md#sources-privacy-and-links) for the layout.

## Browsing and recovery

Home provides Search, Following and a header refresh control. A failed refresh keeps the last good feed visible. Search separates the source chooser from the Videos, Channels and Playlists tabs; the available tabs depend on the source. The filter icon opens the search filter sheet. Active video filters are summarised below the controls. Use Try again after a failed search, or Retry loading more when the next page fails.

Library gives Downloads and Watch later prominent cards, followed by Following, Playlists, History and the two queues. Downloads has direct All, Video and Audio tabs; the filter sheet retains name filtering and ordering. Find channels opens channel discovery. Empty filtered collections offer Clear filters.

The playlist picker has a search field and inline New playlist control. Errors leave it open so the operation can be retried. A published playlist's three-dot sheet offers collection actions; downloading or copying its members does not alter the published playlist.
