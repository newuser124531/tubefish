"""Offline tests for the TubeFish integration, never contacting real providers."""
import io
import json
import os
import sys
import tempfile
import types
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'python')))
import tubefish_sources as sources
import tubefish_downloads as downloads
import youfish
import ytm


class Response(io.BytesIO):
    def __enter__(self):
        return self
    def __exit__(self, *args):
        self.close()


class SourcesIntegration(unittest.TestCase):
    def test_json_no_cookies_or_redirects(self):
        opener = types.SimpleNamespace(open=lambda req, timeout: Response(b'{"data": []}'))
        with patch.object(sources.request, 'build_opener', return_value=opener) as build:
            self.assertEqual(sources._get_json('https://video.example.org/api'), {'data': []})
            self.assertIsInstance(build.call_args.args[0], sources._NoRedirect)
        self.assertEqual(sources._thumbnail('https://video.example.org/t.jpg'), 'https://video.example.org/t.jpg')
        self.assertEqual(sources._thumbnail('http://bad.example.org/t.jpg'), '')

    def test_public_download_plan_and_paging(self):
        u = 'https://www.dailymotion.com/video/x123'
        self.assertTrue(sources.durable_url(u))
        for bad in [u+'?secret=x', u+'#token', 'https://example.org/movie', 'https://archive.org/details/..', 'https://vimeo.com/123/private']:
            self.assertFalse(sources.durable_url(bad), bad)
            with self.assertRaises(ValueError): sources.source_download_args(bad, 'video')
        self.assertEqual(sources.source_download_args(u,'audio')[1:], ('m4a',['-x','--audio-format','m4a']))
        selector, ext, args = sources.source_download_args(u,'video','1080')
        self.assertIn('height<=1080',selector); self.assertEqual(ext,'mkv'); self.assertIn('--remux-video',args)
        with patch.object(sources,'_get_json',return_value={'list':[{'id':'x123','title':'Video'}]}) as api:
            rows = sources.search('dailymotion','film',limit=15,start=15)
            self.assertEqual(rows[0]['url'],u)
            self.assertIn('page=2',api.call_args.args[0])
        with self.assertRaises(ValueError): sources.search('dailymotion','film',limit=15,start=1)
    def test_public_download_never_uses_youtube_session(self):
        import threading
        done=threading.Event(); events=[]
        address='https://vimeo.com/123456'
        with tempfile.TemporaryDirectory() as tmp, patch.object(youfish,'_downloads_dir',return_value=tmp), patch.object(youfish,'_ytdlp_path',return_value='/fake/yt-dlp'), patch.object(youfish,'_ffmpeg_dir',return_value='/fake'), patch.object(youfish,'_ffmpeg_args',return_value=['--ffmpeg-location','/fake']), patch.object(youfish,'get_settings',return_value={'default_quality':'720'}), patch.object(youfish,'_write_cookies_temp') as cookies, patch.object(youfish,'_ensure_pot_server') as pot, patch.object(youfish.subprocess,'Popen',side_effect=RuntimeError('synthetic error with sensitive URL')) as spawn, patch.dict(sys.modules,{'pyotherside':types.SimpleNamespace(send=lambda *a:events.append(a))}):
            self.assertTrue(youfish.download(address,'Public video','video',lambda *a:done.set())['ok'])
            self.assertTrue(done.wait(5))
            args=spawn.call_args.args[0]; self.assertEqual(args[-2:],['--',address])
            self.assertNotIn('--cookies',args); self.assertNotIn('--extractor-args',args)
            cookies.assert_not_called(); pot.assert_not_called()
            self.assertNotIn('sensitive URL',str(events)); self.assertEqual(os.listdir(tmp),[])
    def test_search_models(self):
        record = {'provider':'archive','key':'lecture','title':'Lecture','url':'https://archive.org/details/lecture','channel':'University','thumbnail':'','duration':5}
        with patch.object(sources, 'search', return_value=[record]):
            result = youfish.source_search('archive','lecture')
        self.assertTrue(result['ok'])
        self.assertEqual(result['items'][0]['id'], record['url'])
        self.assertFalse(result['has_more'])
        self.assertFalse(youfish.source_search('vimeo','a')['ok'])

    def test_validate_and_route(self):
        self.assertTrue(youfish.source_validate('https://video.example.org/video')['ok'])
        for bad in ['http://example.org/a','https://127.0.0.1/a','https://user:password@example.org/a','https://video.example.org:8080/a','file:///tmp/video']:
            self.assertFalse(youfish.source_validate(bad)['ok'], bad)
        self.assertEqual(youfish.parse_source_url('https://www.youtube.com/watch?v=dQw4w9WgXcQ')['kind'], 'video')
        self.assertEqual(youfish.parse_source_url('https://example.org/?v=dQw4w9WgXcQ')['kind'], '')
        self.assertEqual(youfish.parse_source_url(None)['kind'], '')
        self.assertEqual(youfish.parse_source_url('https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ')['id'],'dQw4w9WgXcQ')
        self.assertEqual(youfish.parse_source_url('https://u:p@www.youtube.com/watch?v=dQw4w9WgXcQ')['kind'],'')

    def test_public_playback_has_no_login_or_youtube_arguments(self):
        data = {'url':'https://cdn.example.org/movie.mp4','protocol':'https','title':'Video','uploader':'Channel','duration':80,'vcodec':'avc1','acodec':'mp4a','http_headers':{'User-Agent':'test'}}
        with patch.object(youfish, '_ytdlp_path', return_value='/fake/yt-dlp'), patch.object(sources.subprocess, 'run', return_value=types.SimpleNamespace(stdout=json.dumps(data))) as run:
            result = youfish.source_resolve('https://example.org/video')
        self.assertTrue(result['ok'])
        self.assertEqual(result['info']['muxed_url'], data['url'])
        argv = run.call_args.args[0]
        self.assertIn('--ignore-config', argv)
        self.assertIn('--no-playlist', argv)
        self.assertNotIn('--cookies', argv)
        self.assertNotIn('--extractor-args', argv)
        self.assertEqual(argv[-2:], ['--','https://example.org/video'])
        self.assertEqual(result['info']['audio_url'], '')
        for change in [{'has_drm':True}, {'url':'http://insecure.example.org/media'}, {'requested_formats':[{}]}, {'http_headers':{'Cookie':'session'}}, {'protocol':'rtmp'}, {'vcodec':'none'}]:
            with patch.object(sources.subprocess,'run',return_value=types.SimpleNamespace(stdout=json.dumps(dict(data, **change)))):
                self.assertFalse(sources.resolve_public('https://example.org/video','/fake/yt-dlp')['ok'], change)
        self.assertFalse(sources.resolve_public('https://example.org/video','')['ok'])


class QueueIntegration(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.jobs = []
        self.notifications = []
        self.path = os.path.join(self.tmp.name,'queue.json')
        self.q = downloads.DownloadQueue(self.path, youfish._atomic_write_json,
            lambda *args: self.jobs.append(args), lambda: self.notifications.append(True))
    def tearDown(self):
        self.tmp.cleanup()
    def test_serial_failure_continue_pause_retry_restart(self):
        self.assertTrue(self.q.enqueue('first','First','audio')['ok'])
        self.assertTrue(self.q.enqueue('second','Second','video')['ok'])
        self.assertFalse(self.q.enqueue('first','First','audio')['ok'])
        self.assertEqual(len(self.jobs),1)
        self.jobs[0][-1](False,'signed url not persisted')
        self.assertEqual(len(self.jobs),2)
        rows = self.q.snapshot()['rows']
        self.assertEqual([r['state'] for r in rows],['failed','running'])
        self.assertNotIn('signed url', rows[0]['error'])
        self.q.action('', 'pause_all')
        self.jobs[1][-1](True,'')
        self.q.action(rows[0]['key'],'retry')
        self.assertEqual(len(self.jobs),2)
        self.q.action('', 'resume_all')
        self.assertEqual(len(self.jobs),3)
        restored = downloads.DownloadQueue(self.path, youfish._atomic_write_json, lambda *a: None, lambda: None)
        self.assertEqual(restored.snapshot()['rows'][0]['state'],'interrupted')
        self.assertTrue(restored.action(restored.snapshot()['rows'][0]['key'],'remove')['ok'])
        self.assertFalse(self.q.enqueue('https://example.org/video','External','video')['ok'])
        self.assertTrue(self.q.enqueue('https://vimeo.com/123456','External','video')['ok'])
    def test_download_waits_for_required_tools(self):
        ready = {'yt':False,'ffmpeg':False}
        q = downloads.DownloadQueue(self.path,youfish._atomic_write_json,lambda *args:self.jobs.append(args),lambda:None,
            can_start=lambda row: ready['yt'] and (row['kind']=='audio' or ready['ffmpeg']))
        q.enqueue('abcdefghijk','Video','video')
        q.enqueue('ABCDEFGHIJK','Audio','audio')
        self.assertEqual(len(self.jobs),0)
        self.assertEqual([r['state'] for r in q.snapshot()['rows']],['queued','queued'])
        ready['yt']=True; q.pump()
        self.assertEqual(self.jobs[0][2],'audio')
        self.jobs[0][-1](True,'')
        self.assertEqual(len(self.jobs),1)
        ready['ffmpeg']=True; q.pump()
        self.assertEqual(self.jobs[1][2],'video')
    def test_pause_pending_and_stale_completion(self):
        self.q.enqueue('a','A','audio'); self.q.enqueue('b','B','audio')
        b = self.q.snapshot()['rows'][1]['key']
        self.assertTrue(self.q.action(b,'pause')['ok'])
        self.jobs[0][-1](True,'')
        self.jobs[0][-1](True,'')
        self.assertEqual(len(self.jobs),1)
        self.assertTrue(self.q.action(b,'retry')['ok'])
        self.assertEqual(len(self.jobs),2)
        self.assertFalse(self.q.action(b,'remove')['ok'])
    def test_backend_wrappers(self):
        with patch.object(youfish,'_queue_instance',self.q):
            self.assertEqual(youfish.queue_state()['rows'],[])
            self.assertEqual(youfish.queue_start()['rows'],[])
            self.assertTrue(youfish.queue_download('abc','A','audio')['ok'])
            self.assertTrue(youfish.queue_action('','pause_all')['ok'])
        with patch.object(youfish,'_queue_instance',None), patch.object(youfish,'_data_dir',return_value=self.tmp.name), patch.dict(sys.modules,{'pyotherside':types.SimpleNamespace(send=lambda *a:None)}):
            self.assertIsInstance(youfish._download_queue(),downloads.DownloadQueue)


class SessionIntegration(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.old = ytm._session_cookies, ytm._session_suspended
        ytm._session_cookies = None
        ytm._session_suspended = False
        self.p = os.path.join(self.tmp.name, 'cookies.txt')
        with open(self.p,'w') as f:
            f.write('# Netscape HTTP Cookie File\n.youtube.com\tTRUE\t/\tTRUE\t4102444800\tSAPISID\tTEST_SESSION\n.evil.example\tTRUE\t/\tTRUE\t4102444800\tSAPISID\tDO_NOT_IMPORT\n.youtube.com\tTRUE\t/\tFALSE\t4102444800\tSID\tINSECURE\n')
    def tearDown(self):
        ytm._session_cookies, ytm._session_suspended = self.old
        self.tmp.cleanup()
    def test_session_only_and_private_mode(self):
        legacy = os.path.join(self.tmp.name,'youtube_login.json')
        with patch.object(ytm,'_cookies_path',return_value=legacy):
            result = youfish.youtube_import_session_file(self.p)
            self.assertTrue(result['ok']); self.assertEqual(result['count'],1)
            self.assertIn('TEST_SESSION',ytm.netscape_cookies())
            self.assertNotIn('DO_NOT_IMPORT',ytm.netscape_cookies())
            self.assertNotIn('INSECURE',ytm.netscape_cookies())
            ytm.select_account('1',name='Example')
            self.assertFalse(os.path.exists(legacy))
            self.assertEqual(ytm.selected_account()['name'],'Example')
            suspended = youfish.youtube_suspend_session(True)
            self.assertFalse(suspended['logged_in']); self.assertTrue(suspended['session_present'])
            self.assertEqual(ytm.netscape_cookies(),'')
            self.assertFalse(ytm.import_session_file(self.p)['ok'])
            self.assertTrue(youfish.youtube_suspend_session(False)['logged_in'])
            self.assertFalse(youfish.youtube_logout()['logged_in'])
            self.assertFalse(ytm.login_status()['session_present'])
            self.assertEqual(ytm.netscape_cookies(),'')
    def test_vault_round_trip_and_legacy_isolation(self):
        with patch.dict(os.environ, {'HOME': self.tmp.name}):
            path = ytm._cookies_path()
            self.assertTrue(path.startswith(self.tmp.name))
            with open(path, 'w') as f: json.dump({'ytdlp':'LEGACY_SECRET'},f)
            self.assertFalse(ytm.login_status()['logged_in'])
            with open(self.p) as f: cookie = f.read()
            self.assertTrue(youfish.youtube_restore_vault(cookie)['ok'])
            saved = youfish.youtube_session_for_vault()
            self.assertIn('TEST_SESSION', saved)
            self.assertNotIn('LEGACY_SECRET',saved)
            with open(path) as f: self.assertEqual(json.load(f), {'ytdlp':'LEGACY_SECRET'})
            self.assertTrue(youfish.youtube_suspend_session(True)['session_present'])
            self.assertEqual(youfish.youtube_session_for_vault(), '')
            self.assertFalse(youfish.youtube_restore_vault(saved)['ok'])
            youfish.youtube_suspend_session(False)
            youfish.youtube_logout()
            self.assertFalse(os.path.exists(path))
            self.assertTrue(youfish.youtube_restore_vault(saved)['ok'])
            self.assertFalse(os.path.exists(path))
            self.assertFalse(youfish.youtube_restore_vault(saved.replace('4102444800','1'))['ok'])
    def test_invalid_file(self):
        self.assertFalse(ytm.import_session_file(os.path.join(self.tmp.name,'missing'))['ok'])


if __name__ == '__main__': unittest.main()
