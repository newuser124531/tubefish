Modified for TubeFish on 2026-12-13 from FinTube 1.5.3.

# TubeFish

<p align="center"><img src="icons/172x172/harbour-tubefish.png" width="112" alt="TubeFish icon"></p>

TubeFish is a native Sailfish OS video client. Discover videos, follow creators, organise playlists, download media and keep playback running while browsing. Public viewing does not require an account.

Built on FinTube, TubeFish runs inside Sailjail, including its local media proxy and playback helpers.

## Features

- YouTube video, channel and playlist discovery; public search on PeerTube, Dailymotion and Internet Archive.
- A local library with Following, Watch later, playlists, viewing history and separate playback and download queues.
- Native playback with quality selection, available captions and audio tracks, offline media, a mini-player and app-cover controls.
- Video action menus, bulk selection, sorting, filtering and drag-and-drop queue ordering.
- Ambience-aware backgrounds, adjustable density, text and icon sizes, and a choice of Silica or TubeFish original icons.
- Optional YouTube and compatible PeerTube account access.
- Native media-link handling with confirmation before opening received links.

Available features vary by provider. See [supported features and limitations](docs/STATUS.md) and [privacy and data handling](docs/PRIVACY.md).

## Screenshots

| Search | Library | Appearance | Privacy |
| --- | --- | --- | --- |
| <img src="docs/screenshots/search-videos.png" width="200" alt="Search results with video actions and source selection"> | <img src="docs/screenshots/library.png" width="200" alt="Library with downloads, Watch later, Following, playlists, history and queues"> | <img src="docs/screenshots/appearance.png" width="200" alt="Appearance preferences for surface, density, text and icons"> | <img src="docs/screenshots/privacy.png" width="200" alt="Privacy preferences for private viewing, suggestions and content filtering"> |

See the [illustrated walkthrough and full gallery](docs/SCREENSHOTS.md).

## Install

Install the `harbour-tubefish` aarch64 RPM from the [latest stable release](https://github.com/newuser124531/tubefish/releases/latest), directly or through Harpoon. Upgrade over the existing package to preserve your library and settings.

TubeFish targets Sailfish OS 5.2 on ARM64 with Qt 5.6. Playback helpers are managed from Settings and stored in application-owned storage.

See [installation and upgrades](docs/INSTALLATION.md) for setup and troubleshooting, and the [release notes](RELEASE-NOTES.md) for changes in the current version.

## Documentation

| Guide | Contents |
| --- | --- |
| [User guide](docs/USER-GUIDE.md) | Search, playback, library, accounts and preferences |
| [Screenshots and walkthrough](docs/SCREENSHOTS.md) | Illustrated tasks, settings and safe screenshot preparation |
| [Installation](docs/INSTALLATION.md) | Requirements, upgrades and troubleshooting |
| [Supported features and limitations](docs/STATUS.md) | Platform, providers, accounts and known issues |
| [Privacy](docs/PRIVACY.md) | Storage, network requests, sessions and permissions |
| [Architecture](docs/ARCHITECTURE.md) | Runtime components and integration boundaries |
| [Build and release](docs/BUILD.md) | SDK, package verification and source provenance |
| [App icon](docs/BRANDING.md) | Sailfish template, editable master, exports and attribution |
| [Testing](TESTING.md) | Maintained regression suite and device acceptance |
| [Contributing](CONTRIBUTING.md) | Code, documentation and translation changes |
| [Security](SECURITY.md) | Vulnerability reporting |
| [Release validation](docs/RELEASE-REVIEW.md) | Package provenance, checks and device feedback |

## Licence and attribution

TubeFish is an independently maintained derivative of [FinTube](https://github.com/sandstorm244/harbour-fintube) 1.5.3, based on upstream commit [`ee8e0da`](https://github.com/sandstorm244/harbour-fintube/tree/ee8e0da7fc68b147c878a72b053dbaf4cbf8b8e7). The project is licensed under the [GNU General Public License, version 3](LICENSE). Upstream copyright notices and licence terms remain in effect. See [upstream provenance](UPSTREAM.json) and [upstream documentation](docs/UPSTREAM-README.md).

The RPM includes [NOTICE](NOTICE), complete licence texts and the [file-by-file provenance audit](docs/LICENSING-AUDIT.md). Renderer and icon-template terms are identified separately.

TubeFish is not affiliated with YouTube, Google, Jolla or the other supported services. Service terms and content rights continue to apply.
