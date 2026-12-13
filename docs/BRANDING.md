# TubeFish artwork

The editable master is [icons/tubefish.svg](../icons/tubefish.svg). It retains
TubeFish's orange palette and play/fish symbol, fitted to the circular Sailfish
base with a square upper-right corner. The orange is slightly darker to improve
contrast with the white symbol. The canvas is 86 × 86 units; the background
reaches from 0.3 to 85.7 on each axis. The hidden `guides` group contains the
32.025-unit-radius inset circle; keep it hidden when exporting.

The proportions follow the [Sailfish app-icon guidance](https://sailfishos.org/design/icons/)
and its linked icon story and template. Check the 86 px version at actual size
and on light and dark backgrounds after changing the artwork.

To regenerate all four launcher sizes (86, 108, 128 and 172 px) and the in-app
mark, run from the repository root with Python 3 and Inkscape 1.x installed:

```sh
python3 tools/render-app-icons.py
```

The header and application cover use the same 172 px export as the launcher,
with a transparent exterior. No renderer is needed on the phone or during the
RPM build; the exported PNGs are committed.

This revision is a source change. Previously published 0.5.5 RPMs retain their
original icons; a new RPM build is required to deliver the revised assets.

## Attribution and terms

Background geometry is adapted from Jolla's **Sailfish Apps icon library**
media-player base, available from the guidance page, under
[Creative Commons Attribution 3.0 Unported](https://creativecommons.org/licenses/by/3.0/).
Changes: orange colour, TubeFish play/fish foreground, and inset editor guide.
Jolla's template readme waives attribution; this credit is retained for downstream
users. The template geometry retains its CC BY 3.0 terms. TubeFish's foreground
artwork and rendering script use the repository's [GPLv3 licence](../LICENSE).
Jolla and Sailfish are their owners' trademarks.
