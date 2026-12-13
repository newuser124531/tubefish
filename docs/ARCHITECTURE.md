# Architecture

TubeFish separates native presentation, media orchestration, provider access and platform services. It is derived from FinTube's Qt Quick, Python and GStreamer implementation.

| Area | Source | Responsibility |
| --- | --- | --- |
| Application and navigation | `qml/harbour-tubefish.qml`, `qml/pages/` | Screen navigation, shared controls, selection, sheets, mini-player and settings |
| UI logic | `qml/logic.js` | Testable routing, playback decisions, paging and formatting |
| Engine | `python/youfish.py`, `python/innertube.py` | YouTube discovery, extraction, media proxy, library, preferences and helper management |
| Public providers | `python/tubefish_sources.py` | Explicitly selected public API discovery and compatible stream resolution |
| Downloads and accounts | `python/tubefish_downloads.py`, `python/tubefish_accounts.py`, `python/ytm.py` | Download operations and provider session/import workflows |
| Media playback | `src/videoplayer.cpp`, `src/hwvideosink.cpp` | Native GStreamer pipelines, audio and experimental hardware decoding |
| Web sign-in | `src/youtubeweblogin.cpp`, `qml/auth/YouTubeLogin.qml`, `python/youtube_web_login.py` | Isolated browser lifecycle, explicit session handoff and validation |
| Credential storage | `src/sessionvault.cpp` | Asynchronous Sailfish Secrets store, read and removal |
| Link delivery | `src/urlinbox.h`, `src/linkrouter.cpp`, desktop files | URL reception, platform activation and dispatch |
| Packaging | `harbour-tubefish.pro`, `rpm/`, `tools/` | Installation, pinned build environment and release verification |

## Media flow

The UI submits an explicit provider or media selection through the Python bridge. The engine obtains metadata and compatible streams; yt-dlp is used where appropriate. YouTube's primary online path can resolve separate video and audio streams and deliver them through a loopback proxy to the GStreamer player. QtMultimedia handles applicable downloaded media and HLS playback. Player ownership is separate from the browsing page so a supported stream can survive navigation. Provider-specific format limitations remain.

## State and isolation

Local collections and preferences are owned by TubeFish. Stable provider-qualified identities distinguish creators and media across services; timestamps are recorded for new library entries. The private-viewing guard applies to relevant account and history operations. The QML bridge must not persist credentials in UI settings or log sensitive data. The isolated login process and backend helpers must remain in the same Sailjail boundary. The media proxy and optional helper services must bind to loopback only.

## Integration constraints

The native target is Qt 5.6/Sailfish 5.2: use compatible C++ signal connections, Qt Quick imports and JavaScript syntax. Qt 5.15 parser acceptance is not equivalent to target component instantiation. Test D-Bus cold and warm activation independently of desktop-handler registration; Android AppSupport forwarding is a separate system dependency. Do not treat a successful HTTP or parser test as proof of live provider compatibility.

See [privacy](PRIVACY.md) for data and session boundaries and [current support](STATUS.md) for known limitations.

## Source and package boundaries

Only native executables, QML, the seven backend modules, translations, icons, licence notices and required link-compatibility files are installed. The source-only `tests/` tree contains regression fixtures and runners. `tools/` contains maintained build, icon-generation and legacy browser-default restoration utilities. Runtime imports do not run synthetic self-tests or benchmarking processes.
