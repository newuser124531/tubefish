Modified for TubeFish on 2026-12-13 from FinTube 1.5.3.

# TubeFish

<p align="center"><img src="icons/172x172/harbour-tubefish.png" width="112" alt="TubeFish icon"></p>

TubeFish is a native Sailfish OS video client. Discover videos, follow creators, organise local playlists, download media and keep playback running while browsing. Public viewing does not require an account.

Version 0.5.8 includes the device-tested layout corrections, consistent selectable
icon styles, clickable description links and live video cover controls. Silica
icons are the default; TubeFish original remains selectable.
See the [release notes](RELEASE-NOTES.md) and [regression checks](docs/TEST-BUILD.md).

## Features

- YouTube video, channel and playlist discovery; public search on PeerTube, Dailymotion and Internet Archive.
- Local Following, Watch later, playlists, viewing history, and playback and download queues.
- Native playback controls, available captions and audio tracks, quality selection, offline playback and a persistent mini-player.
- Contextual actions, supported bulk operations, sorting and filtering.
- Ambience-aware surfaces, adjustable density, text and icons, and cutout-aware custom headers.
- Optional isolated YouTube sign-in and compatible PeerTube account access.
- Native media-link registration and an explicit confirmation before opening a received link.

Provider capabilities differ. Accounts, secure session persistence and web protection have specific limitations described in [current support](docs/STATUS.md) and [privacy](docs/PRIVACY.md).

## Screenshots

| Search | Library | Appearance | Privacy |
| --- | --- | --- | --- |
| <img src="docs/screenshots/search-videos.png" width="200" alt="Search results with video actions and source selection"> | <img src="docs/screenshots/library.png" width="200" alt="Library with downloads, Watch later, Following, playlists, history and queues"> | <img src="docs/screenshots/appearance.png" width="200" alt="Appearance preferences for surface, density, text and icons"> | <img src="docs/screenshots/privacy.png" width="200" alt="Privacy preferences for private viewing, suggestions and content filtering"> |

See the [illustrated walkthrough and full gallery](docs/SCREENSHOTS.md). Account names are covered in the published images. Visible settings are examples, not a statement of defaults or proof that every feature has passed device testing.

## Install

Install the `harbour-tubefish` aarch64 RPM from [GitHub releases](https://github.com/newuser124531/tubefish/releases), directly or through Harpoon. Upgrade over the existing package to preserve the library and settings.

The supported build target is Sailfish OS 5.2 on ARM64, using Qt 5.6. Other architectures and OS versions are not qualified. Playback tools are managed from Settings and stored in application-owned storage.

Android AppSupport can bypass native link handlers by calling Jolla Browser directly. TubeFish does not currently intercept that route. See [installation and upgrades](docs/INSTALLATION.md) for the 0.5.4 routing workaround's restoration command.

A [release review](docs/RELEASE-REVIEW.md) records the exact package, device feedback, personal-information scan and dependency advisory assessment.

## Documentation

| Guide | Contents |
| --- | --- |
| [User guide](docs/USER-GUIDE.md) | Search, playback, library, accounts and preferences |
| [Screenshots and walkthrough](docs/SCREENSHOTS.md) | Illustrated tasks, settings and safe screenshot preparation |
| [Installation](docs/INSTALLATION.md) | Requirements, upgrades and troubleshooting |
| [Current support](docs/STATUS.md) | Device evidence and known limitations |
| [Privacy](docs/PRIVACY.md) | Storage, network requests, sessions and permissions |
| [Architecture](docs/ARCHITECTURE.md) | Runtime components and integration boundaries |
| [Build and release](docs/BUILD.md) | SDK, package verification and source provenance |
| [App icon](docs/BRANDING.md) | Sailfish template, editable master, exports and attribution |
| [Testing](TESTING.md) | Maintained regression suite and device acceptance |
| [Contributing](CONTRIBUTING.md) | Code, documentation and translation changes |
| [Security](SECURITY.md) | Vulnerability reporting |

## Licence and attribution

TubeFish is an independently maintained derivative of [FinTube](https://github.com/sandstorm244/harbour-fintube) 1.5.3, based on upstream commit [`ee8e0da`](https://github.com/sandstorm244/harbour-fintube/tree/ee8e0da7fc68b147c878a72b053dbaf4cbf8b8e7). The project is licensed under the [GNU General Public License, version 3](LICENSE). Upstream copyright notices and licence terms remain in effect. See [upstream provenance](UPSTREAM.json) and [upstream documentation](docs/UPSTREAM-README.md).

The RPM includes [NOTICE](NOTICE), complete licence texts and the [file-by-file provenance audit](docs/LICENSING-AUDIT.md). Renderer and icon-template terms are identified separately.

TubeFish is not affiliated with YouTube, Google, Jolla or the other supported services. Service terms and content rights continue to apply.
