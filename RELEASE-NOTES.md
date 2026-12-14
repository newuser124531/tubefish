# TubeFish 0.5.9 (prerelease)

- Compact native selectors in Search and Library filter panels, with a text Reset action and a single Apply button.
- **All videos / Shorts only** in YouTube Search filters when **Hide Shorts** is disabled. Hide Shorts retains priority, and existing sort, date and duration choices continue to apply.

Filter changes take effect on Apply; closing the panel discards them.

# TubeFish 0.5.8

Released 14 December 2026.

## Interface

- Consistent Silica and TubeFish original icon styles, selectable in Appearance. Silica is the default, and provider logos retain their colours.
- Corrected follow indicators: a solid bell means Following; a hollow bell means not following.
- Improved button sizing, text wrapping and alignment across Home, Channel, Following, Appearance, Search filters, Library and bulk actions.
- More beside the video title, with the four primary actions arranged in one row or balanced pairs.
- An explicit Show/Hide control and loading feedback for Comments.
- Corrected row heights, spacing and action menus in Related videos.
- Denser Compact search results and smaller queue drag handles, with a floating preview, drop marker and edge scrolling.

## Playback

- Underlined description links that open their exact address in Jolla Browser.
- Live video on the app-switcher cover, with play/pause and Stop controls for the current media.

## Upgrading

Install over the existing package to preserve settings and collections. The stable RPM is identical to 0.5.8-rc2; users of that candidate do not need to reinstall.

Matching build source, checksums and validation records accompany the [release](https://github.com/newuser124531/tubefish/releases/tag/v0.5.8). See [supported features and limitations](docs/STATUS.md) and the [dependency review](docs/DEPENDENCY-REVIEW.md) for outstanding issues, including provider compatibility, remembered sessions and helper maintenance.
