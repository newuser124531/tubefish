# Licensing and provenance audit — 13 December 2026

[provenance.json](../provenance.json) accounts for every tracked file with its
SHA-256, origin, licence and upstream relationship. [UPSTREAM.json](../UPSTREAM.json)
pins FinTube 1.5.3, the inherited RendererNemo implementation, the Jolla template
archive and the two additional licence texts. FinTube files were compared byte
for byte, including renamed files; added text was also compared for similarity
to the complete pinned FinTube tree. `tests/test_engine.py` is the renamed
upstream `python/test_youfish.py`, rather than a new test suite.

Required corrections: changed upstream text files now carry dated modification
notices. Both hardware-renderer files restore Mohammed Sameer's 2014 copyright
and LGPL version 2-or-later notice from RendererNemo. The complete LGPL and
CC BY 3.0 texts, attribution, pins and inventory accompany the source and RPM.
The application remains GPLv3; the renderer's original terms and the icon
background's CC BY 3.0 terms remain identified separately.

Launcher exports come from the committed SVG; custom icon pairs that match the current
generator output name that generator. Legacy raster variants are preserved;
`tools/ui-icon-variants.json` records those that differ from the geometry
reference, checked with CairoSVG 2.8.2. Other rasters are identified as existing
TubeFish additions with no exact editable master recorded. Screenshots
are user-supplied captures, with redaction provenance; embedded third-party
content and marks are not relicensed. The five upstream response fixtures retain
the same qualification. No downloaded playback-helper executable or platform
library is bundled. Their separate review remains in DEPENDENCY-REVIEW.md.

This is a complete comparison against the declared pins, including notices and
packaging. Absence from a pinned tree alone cannot establish independent
authorship; the inventory makes that evidence limit explicit. No additional
licence conflict was identified in the reviewed files.

Run `python3 tools/audit-provenance.py` to detect changes to the audited tree.
To repeat the upstream comparison, supply `--upstream <FinTube-git-checkout>`,
`--renderer <directory-with-renderernemo.cpp-and-renderernemo.h>` and
`--templates <original-Jolla-template.zip>`. Add `--write` only when deliberately
refreshing the inventory after a review. Stage new paths before refreshing.
The inventory omits its own hash to avoid recursion; release checksums cover it.
