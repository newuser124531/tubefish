"""Restricted handoff from TubeFish's own transient sign-in profile.

The C++ controller creates and owns a unique 0700 directory on tmpfs, starts
an ordinary Gecko browser window in the same Sailjail, and requires an explicit
Connect action before passing this path to the backend. No stock browser,
password database, Google-domain cookie or other profile is inspected.
"""
import os
import re
import sqlite3
import stat
from pathlib import Path

import ytm


def _owned(path, directory=False):
    info = path.lstat()
    kind = stat.S_ISDIR if directory else stat.S_ISREG
    return info.st_uid == os.geteuid() and kind(info.st_mode) and not stat.S_ISLNK(info.st_mode)


def connect(profile):
    """Read only the exact app-owned profile after the browser has exited.

    Return a credential-free status. The caller destroys the profile after
    completion, whether the account check succeeds or fails.
    """
    try:
        if not isinstance(profile, str) or not re.fullmatch(r'/tmp/tubefish-youtube-[A-Za-z0-9]{6}', profile):
            raise ValueError('Invalid login profile')
        root = Path(profile)
        if not _owned(root, directory=True) or stat.S_IMODE(root.stat().st_mode) != 0o700:
            raise ValueError('Invalid login profile')
        marker = root / '.tubefish-connect'
        if not _owned(marker) or marker.stat().st_size != 8 or marker.read_bytes() != b'connect\n':
            raise ValueError('Missing consent')
        # The documented Gecko profile layout is .mozilla under the chosen root.
        # The root layout is also accepted for different Gecko package versions;
        # no recursive search or fallback to any system/browser paths.
        candidates = []
        for directory in (root, root / '.mozilla'):
            if not directory.exists():
                continue
            if not _owned(directory, directory=True):
                raise ValueError('Invalid browser directory')
            db = directory / 'cookies.sqlite'
            if db.exists() or db.is_symlink():
                if not _owned(db) or db.stat().st_size > 16 * 1024 * 1024:
                    raise ValueError('Invalid browser storage')
                for extension in ('-wal', '-shm'):
                    sidecar = Path(str(db) + extension)
                    if sidecar.exists() or sidecar.is_symlink():
                        if not _owned(sidecar) or sidecar.stat().st_size > 16 * 1024 * 1024:
                            raise ValueError('Invalid browser storage')
                candidates.append(db)
        if len(candidates) != 1:
            return {'ok': False, 'error': 'No browser session found. Sign in again.'}
        con = sqlite3.connect(candidates[0].as_uri() + '?mode=ro', uri=True, timeout=2)
        try:
            con.execute('PRAGMA query_only=ON')
            rows = con.execute('''SELECT name, value, host, path, expiry, isSecure FROM moz_cookies
                                  WHERE lower(host) IN ('.youtube.com','youtube.com','www.youtube.com')
                                  AND path='/' AND isSecure=1 LIMIT 256''').fetchall()
        finally:
            con.close()
        # Restrict the handoff before serialisation. The backend independently
        # validates names, values, scope, expiry and secure flag again.
        rows = [r for r in rows if r[0] in ytm._AUTH_COOKIE_NAMES and isinstance(r[1], str)
                and 0 < len(r[1]) <= 8192 and all(33 <= ord(c) <= 126 and c != ';' for c in r[1])]
        return ytm.connect_web_session(ytm._netscape_from_rows(rows))
    except Exception:
        return {'ok': False, 'error': 'Could not verify the YouTube session.'}
