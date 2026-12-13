# User guide

## Navigation

The main tabs are Home, Search and Library. Home provides recent media and shortcuts; Following is available from Home and Library. The gear opens Settings, including Accounts. The mini-player remains above the navigation area when supported playback is minimised.

## Find and follow media

Enter a search term or paste a media link in Search and press the search button. Choose the provider explicitly. YouTube offers Videos, Channels and Playlists; the other providers expose the search types implemented for that service. YouTube video search provides sorting, date and duration filters. Apply the filter sheet to submit the updated search. The default provider can be changed in Sources.

Follow a supported channel directly from its result or creator page. Following is a local creator directory; follow/unfollow does not change the remote account. PeerTube follows retain the originating server. Use channel pages to browse the available uploads and published playlists.

## Playback

Open a video to play it. The player provides transport controls, quality, captions and available audio tracks. Captions depend on tracks provided by the source. The player can be minimised while browsing; use the mini-player to resume or stop. Fullscreen and double-tap seeking are configurable. The queue controls playback order; disabling autoplay prevents automatic advancement. Description and comments expand in the video page where supported.

Native playback uses GStreamer for the primary online path and QtMultimedia for applicable local and HLS streams. Hardware decoding is experimental. If a stream is unavailable, try another supported quality or source; not all formats are playable.

## Library

- **Watch later:** save videos locally with the bookmark action.
- **Playlists:** create collections, add videos, play all, shuffle or remove entries. Published YouTube playlists can be saved as local mirrors; operations may cover only retrieved items (up to 200 per retrieved collection), not an entire remote collection.
- **Downloads:** manage media available offline. Select audio or video where supported. Video downloads may require merging by ffmpeg. The download queue records pending or interrupted transfers; retry an interrupted transfer when required.
- **History:** browse recorded viewing activity and resume positions. Private viewing suppresses new automatic history and resume records.
- **Queues:** add media to playback or download queues, use Play next where available and reorder the playback queue manually.

On supported media lists, long-press an item to enter multi-selection. Tap additional rows, then use the contextual action bar. Select-all applies to loaded items. Destructive operations require confirmation. Search multi-selection currently covers video results; not every channel or playlist result type supports bulk actions. Downloads, Following and Playlists provide date/name sorting in either direction and relevant filters. Older items without recorded dates retain their relative order.

## Accounts

Public viewing is the default. Under Settings → Accounts, choose YouTube or PeerTube.

**YouTube:** start the isolated sign-in browser, complete authentication on the provider's website, then tap Connect. TubeFish validates the session. Stay signed in requests encrypted storage; confirm successful saving before closing the app. If automatic restoration requires device authentication, use Unlock saved session. An advanced session-file import is available; treat such files as credentials. This is not official Google OAuth. Browser restrictions, session expiry or encrypted storage errors may prevent connection or restoration. Import follows and playlists into the local library as needed. Switching YouTube identity within a connected session is not independent multi-account profile management.

**PeerTube:** enter the public HTTPS origin of the server where the account exists, then sign in with supported credentials. Follow import is available on compatible instances. External identity providers and two-factor sign-in are not supported by this flow; sessions are held in memory.

## Preferences

Appearance provides editorial or wallpaper surfaces, density, text size and icon size. Changes apply to the redesigned shared controls; some inherited controls retain their system sizing. Playback settings include preferred quality, captions, double-tap seeking, queue autoplay and audio controls. Sources, download location, history, private viewing, web protection and tools are configured separately. See [privacy](PRIVACY.md) for protection coverage and limitations.

## Browsing and recovery

Home provides Search, Following and a header refresh control. A failed refresh keeps the last good feed visible. Search separates the source chooser from the Videos, Channels and Playlists tabs; the available tabs depend on the source. The filter icon opens the search filter sheet. Active video filters are summarised below the controls. Use Try again after a failed search, or Retry loading more when the next page fails.

Library gives Downloads and Watch later prominent cards, followed by Following, Playlists, History and the two queues. Downloads has direct All, Video and Audio tabs; the filter sheet retains name filtering and ordering. Find channels opens channel discovery. Empty filtered collections offer Clear filters.

The playlist picker has a search field and inline New playlist control. Errors leave it open so the operation can be retried. A published playlist's three-dot sheet offers collection actions; downloading or copying its members does not alter the published playlist.
