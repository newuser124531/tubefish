#!/usr/bin/env python3
"""Regenerate bundled monochrome icons; CairoSVG needed only on development host."""
from pathlib import Path
import os
import argparse
import json
os.chdir(Path(__file__).resolve().parent.parent)
import cairosvg
icons={
'filter-silica':'<path d="M3 4h18l-7 8v7l-4 2v-9L3 4z"/>',
'follow-filled':'<path fill="currentColor" stroke="none" d="M4 18c3-4 3-7 3-9a5 5 0 0 1 10 0c0 2 0 5 3 9H4zm6 2h4a2 2 0 0 1-4 0z"/>',
'home':'<path d="M3 10l9-7 9 7v11h-6v-7H9v7H3z"/>',
'search':'<circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/>',
'subscriptions':'<rect x="3" y="8" width="18" height="13" rx="2"/><path d="M6 5h12M9 2h6m-5 10 5 2.5-5 2.5z"/>',
'library':'<path d="M4 4v16m5-16v16m5-15 6 15M3 21h19"/>',
'channels':'<circle cx="10" cy="8" r="3.5"/><path d="M3 20v-2a7 7 0 0 1 14 0v2m2-12a3 3 0 0 1 0 6m3 6v-2a5 5 0 0 0-3-4"/>',
'settings':'<circle cx="12" cy="12" r="3"/><path d="M10 2h4l1 3 3 1 3-1 2 4-2 3 1 3-2 4-3-1-3 1-1 3h-4l-1-3-3-1-3 1-2-4 2-3-1-3 2-4 3 1 3-1z" transform="translate(0 0) scale(.96)"/>',
'download':'<path d="M12 3v12m-5-5 5 5 5-5M4 16v5h16v-5"/>',
'queue':'<path d="M3 5h14M3 10h14M3 15h8m6-2v8m-4-4h8"/>',
'playlist':'<path d="M3 5h18M3 10h18M3 15h10m2-1 6 3.5-6 3.5z"/>',
'history':'<path d="M3 11a9 9 0 1 1 2 7M3 5v6h6m3-5v6l4 2"/>',
'refresh':'<path d="M20 8a8.5 8.5 0 1 0 .5 7M20 3v5h-5"/>',
'save':'<path d="M6 3h12v18l-6-4-6 4z"/>',
'share':'<circle cx="5" cy="12" r="3"/><circle cx="19" cy="5" r="3"/><circle cx="19" cy="19" r="3"/><path d="m8 11 8-5m-8 7 8 5"/>',
'play':'<path d="m8 4 13 8-13 8z"/>',
'pause':'<path d="M8 5v14m8-14v14" stroke-width="3"/>',
'close':'<path d="m6 6 12 12M18 6 6 18"/>',
'check':'<path d="m4 12 5 5 11-11"/>',
'delete':'<path d="M3 6h18m-15 0 1 15h10l1-15M9 6V3h6v3m-5 4v7m4-7v7"/>',
'account':'<circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/>',
'chevron':'<path d="m9 5 7 7-7 7"/>',
'back':'<path d="m14 5-7 7 7 7"/>',
'plus':'<path d="M12 4v16M4 12h16"/>',
'more':'<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>',
'link':'<path d="M10 13l4-4m-6 6-2 2a4 4 0 0 1-6-6l5-5a4 4 0 0 1 6 0m2 2 3-3a4 4 0 0 1 6 6l-5 5a4 4 0 0 1-6 0" transform="translate(1 2) scale(.9)"/>',
'copy':'<rect x="8" y="8" width="13" height="13" rx="2"/><path d="M16 5V3H3v13h2"/>',
'filter':'<path d="M3 5h18M6 12h12m-9 7h6"/><circle cx="7" cy="5" r="2"/><circle cx="15" cy="12" r="2"/>'}
Path('qml/pages/tube-icons').mkdir(exist_ok=True)
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--verify', action='store_true', help='Check reproducible exports without changing files')
parser.add_argument('--only', choices=sorted(icons), help='Regenerate one icon pair')
args = parser.parse_args()
preserved = set(json.loads(Path("tools/ui-icon-variants.json").read_text())["preserved"])
if args.only in preserved:
    parser.error("This legacy raster is preserved; its exact historical vector master is not recorded.")
for name,shape in icons.items():
    if name in preserved:
        continue
    if args.only and name != args.only:
        continue
    for suffix,col in [('light','#ffffff'),('dark','#151515')]:
        stroke_width = 0.85 if name == 'filter-silica' else 1.65
        svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="144" height="144" viewBox="0 0 24 24"><g fill="none" stroke="{col}" stroke-width="{stroke_width}" color="{col}" stroke-linecap="round" stroke-linejoin="round">{shape}</g></svg>'
        target=Path(f'qml/pages/tube-icons/{name}-{suffix}.png')
        rendered=cairosvg.svg2png(bytestring=svg.encode())
        if args.verify:
            if not target.exists() or target.read_bytes()!=rendered:
                raise SystemExit('Export differs: '+str(target))
        else:
            target.write_bytes(rendered)
