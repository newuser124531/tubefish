"""Durable serial download queue. Completed media remains in the existing library.

The underlying download engine owns process lifetime and registration. Pausing the
queue lets the active job finish; a failed or interrupted item never stalls later
jobs and is retried only by an explicit user action.
"""
import json
import threading
import uuid


class DownloadQueue:
    def __init__(self, path, save, start, notify, can_start=None):
        self.path = path
        self.save = save
        self.start = start
        self.notify = notify
        self.can_start = can_start or (lambda row: True)
        self.lock = threading.RLock()
        self.active = None
        self.paused = False
        self.rows = []
        try:
            with open(path, encoding='utf-8') as f:
                data = json.load(f)
            self.paused = bool(data.get('paused', False))
            self.rows = [r for r in data.get('rows', []) if isinstance(r, dict) and r.get('key') and r.get('id') and r.get('kind') in ('video', 'audio')]
            for row in self.rows:
                if row.get('state') == 'running':
                    row['state'] = 'interrupted'
                    row['error'] = 'Interrupted; tap Retry to start again.'
        except (OSError, ValueError, TypeError, AttributeError):
            pass

    def snapshot(self):
        with self.lock:
            return {'paused': self.paused, 'rows': [dict(r) for r in self.rows]}

    def changed(self):
        self.save(self.path, self.snapshot())
        try:
            self.notify()
        except Exception:
            pass  # the UI may have already closed; durable state is the authority

    def enqueue(self, video_id, title, kind):
        if not isinstance(video_id, str) or not video_id or kind not in ('audio', 'video'):
            return {'ok': False, 'error': 'Invalid download.'}
        if '://' in video_id:
            from tubefish_sources import durable_url
            if not durable_url(video_id):
                return {'ok': False, 'error': 'This link cannot be saved safely.'}
        with self.lock:
            if any(r['id'] == video_id and r['kind'] == kind for r in self.rows):
                return {'ok': False, 'error': 'Already in download queue.'}
            self.rows.append({'key': uuid.uuid4().hex, 'id': video_id, 'title': str(title or video_id), 'kind': kind, 'state': 'queued', 'error': ''})
            self.changed()
        self.pump()
        return {'ok': True}

    def pump(self):
        with self.lock:
            if self.active is not None or self.paused:
                return
            row = next((r for r in self.rows if r['state'] == 'queued' and self.can_start(r)), None)
            if row is None:
                return
            self.active = row['key']
            key = self.active
            row['state'] = 'running'
            row['error'] = ''
            self.changed()
        # The underlying callback can fire immediately (missing ffmpeg) or on a worker.
        try:
            self.start(row['id'], row['title'], row['kind'], lambda ok, msg: self.finished(key, ok, msg))
        except Exception:
            self.finished(key, False, 'Could not start download.')

    def finished(self, key, ok, msg):
        with self.lock:
            if self.active != key:
                return
            self.active = None
            if ok:
                self.rows = [r for r in self.rows if r['key'] != key]
            else:
                for row in self.rows:
                    if row['key'] == key:
                        row['state'] = 'failed'
                        # yt-dlp errors can contain signed stream URLs. Keep the durable error generic.
                        row['error'] = 'Download failed. Check playback tools, connection and storage; then retry.'
            self.changed()
        self.pump()

    def action(self, key, action):
        with self.lock:
            if action in ('pause_all', 'resume_all'):
                self.paused = action == 'pause_all'
            else:
                row = next((r for r in self.rows if r['key'] == key), None)
                if row is None or row['key'] == self.active:
                    return {'ok': False, 'error': 'The active download must finish before it can be changed.'}
                if action == 'remove':
                    self.rows.remove(row)
                elif action == 'retry' and row['state'] in ('failed', 'interrupted', 'paused'):
                    row['state'], row['error'] = 'queued', ''
                elif action == 'pause' and row['state'] == 'queued':
                    row['state'] = 'paused'
                else:
                    return {'ok': False, 'error': 'This action is not available.'}
            self.changed()
        self.pump()
        return {'ok': True}
