#!/usr/bin/env python3
"""Check every tracked file; --write additionally requires the pinned references."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = 'provenance.json'


def git(*args, cwd=ROOT):
    return subprocess.check_output(['git', '-C', str(cwd), *args])


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()


def files():
    return sorted(git('ls-files', '-z').decode().rstrip('\0').split('\0'))


def verify_references(args, pins):
    commit = pins['upstream_commit']
    if git('rev-parse', commit+'^{tree}', cwd=args.upstream).decode().strip() != pins['upstream_tree']:
        raise ValueError('FinTube tree does not match the pin')
    names = git('ls-tree', '-r', '--name-only', commit, cwd=args.upstream).decode().splitlines()
    upstream = {p:git('show', commit+':'+p, cwd=args.upstream) for p in names}
    for source in pins['additional_sources']:
        if source['id'] == 'jolla-icons':
            if sha(args.templates.read_bytes()) != source['sha256']:
                raise ValueError('Jolla archive does not match the pin')
            with zipfile.ZipFile(args.templates) as archive:
                data = {p:archive.read(p) for p in source['files']}
        elif source['id'] == 'renderer':
            data = {p:(args.renderer/Path(p).name).read_bytes() for p in source['files']}
        else:
            continue
        for name, expected in source['files'].items():
            if sha(data[name]) != expected['sha256']:
                raise ValueError('Reference hash differs: '+name)
            if 'git_blob' in expected and blob(data[name]) != expected['git_blob']:
                raise ValueError('Reference Git blob differs: '+name)
    return upstream


def inventory(upstream, pins):
    records = []
    preserved = set(json.loads((ROOT/"tools/ui-icon-variants.json").read_text())["preserved"])
    icon_names = set(__import__('re').findall(r"^'([^']+)':", (ROOT/'tools/generate-ui-icons.py').read_text(), __import__('re').M))
    for name in files():
        data = (ROOT/name).read_bytes()
        original = 'python/test_youfish.py' if name == 'tests/test_engine.py' else name.replace('tubefish', 'fintube')
        record = {'path':name, 'sha256':None if name == MANIFEST else sha(data),
                  'status':'added', 'license':'GPL-3.0-only', 'origin':'TubeFish repository addition; no separate third-party source declared'}
        if original in upstream:
            source = upstream[original]
            record.update(status='unchanged' if data == source else 'modified', origin='FinTube 1.5.3',
                          upstream={'source':'fintube', 'path':original, 'sha256':sha(source), 'git_blob':blob(source)})
        if name in ('src/hwvideosink.cpp', 'src/hwvideosink.h'):
            record.update(license='LGPL-2.0-or-later', secondary_source={'source':'renderer',
                          'path':'src/renderernemo'+Path(name).suffix}, notice='Original copyright/licence restored; adaptation and modification notice retained')
        if name == 'icons/tubefish.svg' or name.endswith('/tubefish-mark.png') or name.startswith('icons/') and name.endswith('.png'):
            record.update(status='generated' if name.endswith('.png') else 'adapted',
                          license='GPL-3.0-only AND CC-BY-3.0', origin='Jolla background geometry; TubeFish foreground',
                          secondary_source={'source':'jolla-icons', 'path':'Sailfish-Apps-icon-template/Sailfish-Apps-icon-library/svg/icon-launcher-mediaplayer.svg'},
                          generated_from=['icons/tubefish.svg', 'tools/render-app-icons.py'] if name.endswith('.png') else [])
        elif name.startswith('qml/pages/tube-icons/'):
            base=Path(name).stem.rsplit('-',1)[0]
            if base in icon_names and base not in preserved:
                record.update(status='generated', generated_from=['tools/generate-ui-icons.py'])
            else:
                record['origin']='TubeFish repository artwork; exact editable master not recorded for this raster'
                if base in preserved:
                    record['geometry_reference']=['tools/generate-ui-icons.py','tools/ui-icon-variants.json']
            if base in ('youtube','peertube'):
                record['rights_note']='Service identifier; trademark rights remain with the owner'
        if name.startswith('docs/screenshots/'):
            record.update(origin='User-supplied TubeFish 0.5.9 capture, 2026-12-14; image pixels preserved, non-visual metadata removed',
                          rights_note='Project licence covers project contributions; displayed third-party thumbnails and service marks retain their owners\' rights')
        if name.startswith('tests/fixtures/'):
            record['rights_note']='Upstream recorded response fixture; third-party content/marks retain their owners\' rights'
        if name.startswith('licenses/') or name == 'LICENSE':
            record['license']='LicenseRef-Verbatim-License'
        if name == 'licenses/LGPL-2.0-or-later.txt':
            record['origin']='GNU Library General Public License version 2; gnu-lgpl pin in UPSTREAM.json'
        if name == 'licenses/CC-BY-3.0.txt':
            record['origin']='Creative Commons Attribution 3.0 legal code; cc-license pin in UPSTREAM.json'
        records.append(record)
    return {'schema_version':1, 'review_date':'2026-12-14', 'pins':'UPSTREAM.json',
            'scope':'Every git-tracked file. Added means absent at the declared pin, not proof of independent authorship. Operating-system libraries and separately downloaded helpers are not bundled.',
            'self_hash':'provenance.json excludes its own digest; release SHA256SUMS covers its exact archived bytes.',
            'counts':dict(sorted(Counter(r['status'] for r in records).items())), 'files':records}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    parser.add_argument('--upstream', type=Path)
    parser.add_argument('--renderer', type=Path)
    parser.add_argument('--templates', type=Path)
    args=parser.parse_args()
    pins=json.loads((ROOT/'UPSTREAM.json').read_text())
    target=ROOT/MANIFEST
    if any((args.upstream,args.renderer,args.templates)) and not all((args.upstream,args.renderer,args.templates)):
        parser.error('Supply all three pinned-reference locations together')
    upstream=verify_references(args,pins) if args.upstream else None
    if args.write:
        if upstream is None:
            parser.error('--write requires all pinned-reference locations')
        target.write_text(json.dumps(inventory(upstream,pins),indent=2)+'\n')
    manifest=json.loads(target.read_text())
    if [r['path'] for r in manifest['files']] != files():
        raise ValueError('Inventory does not cover exactly the tracked file set')
    for record in manifest['files']:
        name=record['path']; data=(ROOT/name).read_bytes()
        if name != MANIFEST and sha(data) != record['sha256']:
            raise ValueError('File changed since audit: '+name)
        if record['status'] == 'modified':
            if name == 'README.md':
                notice = (ROOT/'NOTICE').read_bytes()
                if b'README.md was modified for TubeFish on 2026-12-13' not in notice:
                    raise ValueError('Missing modification notice: '+name)
            elif b'Modified for TubeFish on 2026-12-13' not in data[:1024]:
                raise ValueError('Missing modification notice: '+name)
    for source in pins['additional_sources']:
        if source['id'] in ('gnu-lgpl','cc-license'):
            for name, expected in source['files'].items():
                if sha((ROOT/'licenses'/name).read_bytes()) != expected['sha256']:
                    raise ValueError('Licence text differs: '+name)
    for name in ('src/hwvideosink.cpp','src/hwvideosink.h'):
        if b'Copyright (C) 2014 Mohammed Sameer' not in (ROOT/name).read_bytes():
            raise ValueError('Missing renderer copyright')
    if upstream is not None and manifest != inventory(upstream,pins):
        raise ValueError('Stored classifications differ from pinned references')
    print('Provenance OK:',len(manifest['files']),'tracked files;',json.dumps(manifest['counts'],sort_keys=True))


if __name__ == '__main__':
    main()
