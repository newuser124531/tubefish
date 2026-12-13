#!/usr/bin/python3
"""Manage native HTTP(S) defaults; this cannot override direct Android browser calls."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROUTER = 'harbour-tubefish-links.desktop'
BROWSER = 'sailfish-browser.desktop'
SCHEMES = ('x-scheme-handler/http', 'x-scheme-handler/https')


def state_path(root=None):
    config = Path(root) if root is not None else Path(os.environ.get('XDG_CONFIG_HOME') or Path.home()/'.config')
    folder = config/'tubefish-link-router'
    if folder.is_symlink():
        raise ValueError('Linked routing settings directory; no changes made')
    path = folder/'state.json'
    if path.is_symlink():
        raise ValueError('Linked routing record; no changes made')
    return path


def query(scheme, run=subprocess.run):
    return run(['xdg-mime', 'query', 'default', scheme], check=True,
               capture_output=True, text=True).stdout.strip()


def set_default(scheme, desktop, run=subprocess.run):
    run(['xdg-mime', 'default', desktop, scheme], check=True,
        capture_output=True, text=True)


def read_state(path):
    if path.stat().st_size > 4096:
        raise ValueError('Unexpected routing record')
    data = json.loads(path.read_text())
    if data != {'schema': 1, 'previous': {scheme: BROWSER for scheme in SCHEMES}}:
        raise ValueError('Unexpected routing record; existing choices retained')
    return data


def status(root=None, run=subprocess.run):
    path = state_path(root)
    current = {scheme: query(scheme, run) for scheme in SCHEMES}
    return {'enabled': all(value == ROUTER for value in current.values()),
            'current': current, 'restore_record': path.is_file(),
            'scope': 'native_browser_defaults_only', 'android_handoff': 'not_checked'}


def enable(root=None, run=subprocess.run):
    path = state_path(root)
    current = {scheme: query(scheme, run) for scheme in SCHEMES}
    if path.exists():
        read_state(path)
        if all(value == ROUTER for value in current.values()):
            return status(root, run)
        raise ValueError('A restore record already exists; run disable before enabling again')
    if any(value != BROWSER for value in current.values()):
        raise ValueError('This router supports Jolla Browser as the existing HTTP and HTTPS default; no changes made')
    path.parent.mkdir(parents=True, mode=0o700, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix='.state-', dir=str(path.parent))
    try:
        with os.fdopen(fd, 'w') as stream:
            json.dump({'schema': 1, 'previous': current}, stream)
            stream.write('\n')
        os.replace(temporary, path)
    finally:
        Path(temporary).unlink(missing_ok=True)
    try:
        for scheme in SCHEMES:
            set_default(scheme, ROUTER, run)
        if not status(root, run)['enabled']:
            raise RuntimeError('The system did not select the link router')
    except Exception:
        # Restore only defaults still pointing at this router, preserving other choices.
        for scheme in SCHEMES:
            if query(scheme, run) == ROUTER:
                set_default(scheme, current[scheme], run)
        if all(query(scheme, run) == current[scheme] for scheme in SCHEMES):
            path.unlink()
        raise
    return status(root, run)


def disable(root=None, run=subprocess.run):
    path = state_path(root)
    if not path.exists():
        result = status(root, run)
        if any(value == ROUTER for value in result['current'].values()):
            raise ValueError('No restore record; select your browser in system settings')
        return result
    data = read_state(path)
    for scheme in SCHEMES:
        if query(scheme, run) == ROUTER:
            set_default(scheme, data['previous'][scheme], run)
    if any(query(scheme, run) == ROUTER for scheme in SCHEMES):
        raise RuntimeError('Routing restoration incomplete; the restore record was retained')
    path.unlink()
    return status(root, run)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('enable', 'disable', 'status'))
    args = parser.parse_args()
    if os.getuid() == 0:
        raise ValueError('Run as the normal phone user, without devel-su')
    result = {'enable': enable, 'disable': disable, 'status': status}[args.action]()
    print(json.dumps(result, indent=2))
    if args.action == 'enable':
        print('Native HTTP/HTTPS defaults now point to the TubeFish link router.')
        print('This does not verify Android routing. AppSupport can call Jolla Browser directly and bypass these defaults.')
        print('To restore browser defaults: python3 /usr/share/harbour-tubefish/tools/android-links.py disable')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        raise SystemExit('Link routing stopped: ' + str(error))
