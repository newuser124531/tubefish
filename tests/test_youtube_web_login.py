"""Offline authentication regressions. Synthetic session strings only."""
import os
import sys
import sqlite3
import shutil
import tempfile
import unittest
import uuid
import urllib.request
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'python'))
import ytm
import youfish
import youtube_web_login as web

COOKIE = '# Netscape HTTP Cookie File\n.youtube.com\tTRUE\t/\tTRUE\t4102444800\tSAPISID\tSYNTHETIC_TEST\n'
ACCOUNT = {'accountItem': {'accountName': {'simpleText':'Example channel'}}}


class WebSessionTests(unittest.TestCase):
    def setUp(self):
        self.old = ytm._session_cookies, ytm._session_suspended, ytm._session_media_allowed
        ytm._session_cookies = None
        ytm._session_suspended = False
        ytm._session_media_allowed = False
        self.root = Path('/tmp') / ('tubefish-youtube-' + uuid.uuid4().hex[:6])
        self.root.mkdir(mode=0o700)
        self.addCleanup(shutil.rmtree, self.root, True)
        (self.root / '.tubefish-connect').write_bytes(b'connect\n')
        settings = patch.object(youfish, '_settings_path', return_value=str(self.root / 'settings.json'))
        settings.start()
        self.addCleanup(settings.stop)

    def tearDown(self):
        ytm._session_cookies, ytm._session_suspended, ytm._session_media_allowed = self.old

    def jar(self, rows, name='.mozilla'):
        d = self.root / name
        d.mkdir(mode=0o700, exist_ok=True)
        db = d / 'cookies.sqlite'
        with sqlite3.connect(str(db)) as con:
            con.execute('CREATE TABLE moz_cookies (name, value, host, path, expiry, isSecure)')
            con.executemany('INSERT INTO moz_cookies VALUES (?,?,?,?,?,?)', rows)
        return db

    def test_connect_uses_own_session_and_checks_account(self):
        self.jar([
            ('SAPISID','SYNTHETIC_TEST','.youtube.com','/',4102444800,1),
            ('SID','DO_NOT_IMPORT_GOOGLE','.google.com','/',4102444800,1),
            ('SID','DO_NOT_IMPORT_OTHER','.evil.example','/',4102444800,1),
            ('SID','DO_NOT_IMPORT_INSECURE','.youtube.com','/',4102444800,0),
            ('SID','DO_NOT_IMPORT_EXPIRED','.youtube.com','/',1,1),
            ('unknown','DO_NOT_IMPORT_NAME','.youtube.com','/',4102444800,1),
        ])
        def verify(*args, **kwargs):
            self.assertFalse(ytm.login_status()['logged_in'])
            self.assertEqual(args[0], 'account/accounts_list')
            self.assertEqual(kwargs['candidate']['sapisid'], 'SYNTHETIC_TEST')
            return ACCOUNT
        with patch.object(ytm, '_innertube', side_effect=verify) as api:
            result = youfish.youtube_connect_web_profile(str(self.root))
            self.assertTrue(result['ok'],result)
            api.assert_called_once()
        self.assertEqual(result['name'],'Example channel')
        self.assertNotIn('SYNTHETIC_TEST',str(result))
        self.assertEqual(ytm.selected_account()['name'],'Example channel')
        self.assertIn('SYNTHETIC_TEST',ytm.netscape_cookies())
        self.assertNotIn('DO_NOT_IMPORT',ytm.netscape_cookies())
        self.assertEqual(ytm.playback_cookies(),'')
        self.assertEqual(youfish._write_cookies_temp(),'')
        self.assertFalse(youfish._signed_in())
        path = youfish._write_cookies_temp(account=True)
        try:
            self.assertIn('SYNTHETIC_TEST',Path(path).read_text())
        finally:
            os.unlink(path)
        self.assertTrue(youfish.youtube_allow_account_media(True)['account_media'])
        self.assertTrue(youfish._signed_in())
        self.assertIn('SYNTHETIC_TEST',ytm.playback_cookies())
        self.assertFalse(youfish.youtube_allow_account_media(False)['account_media'])
        self.assertEqual(ytm.playback_cookies(),'')
        self.assertTrue(youfish.youtube_allow_account_media(True)['account_media'])
        ytm.suspend_session(True)
        self.assertEqual(ytm.playback_cookies(),'')
        ytm.suspend_session(False)
        self.assertEqual(ytm.playback_cookies(),'')
        self.assertFalse(ytm.login_status()['account_media'])
        with patch.object(ytm,'_cookies_path',return_value=str(self.root/'legacy.json')):
            ytm.logout()
        self.assertFalse(ytm.login_status()['session_present'])
        self.assertFalse(youfish.youtube_allow_account_media(True)['account_media'])

    def test_only_explicit_owned_profile(self):
        self.jar([('SAPISID','SYNTHETIC_TEST','.youtube.com','/',4102444800,1)])
        with patch.object(ytm,'connect_web_session') as connect:
            self.assertFalse(web.connect('/tmp')['ok'])
            self.assertFalse(web.connect(str(self.root / '.mozilla'))['ok'])
            (self.root/'.tubefish-connect').unlink()
            self.assertFalse(web.connect(str(self.root))['ok'])
            (self.root/'.tubefish-connect').write_bytes(b'connect\n')
            self.root.chmod(0o755)
            self.assertFalse(web.connect(str(self.root))['ok'])
            self.root.chmod(0o700)
            db = self.root/'.mozilla'/'cookies.sqlite'
            other = db.with_suffix('.other')
            db.rename(other)
            db.symlink_to(other)
            self.assertFalse(web.connect(str(self.root))['ok'])
            db.unlink(); other.rename(db)
            self.jar([('SAPISID','SECOND','.youtube.com','/',4102444800,1)],name='.')
            self.assertFalse(web.connect(str(self.root))['ok'])
            connect.assert_not_called()

    def test_validation_failure_does_not_activate_or_replace(self):
        self.assertTrue(ytm.import_session_text(COOKIE.replace('SYNTHETIC_TEST','EXISTING'))['ok'])
        for reply in ({}, {'responseContext':{'mainAppWebResponseContext':{'loggedOut':True}}, **ACCOUNT}, RuntimeError('synthetic sensitive error')):
            config = {'side_effect': reply} if isinstance(reply, Exception) else {'return_value':reply}
            with patch.object(ytm,'_innertube',**config):
                r = ytm.connect_web_session(COOKIE)
                self.assertFalse(r['ok'])
                self.assertNotIn('sensitive error',str(r))
                self.assertIn('EXISTING',ytm.netscape_cookies())
        self.assertFalse(ytm.connect_web_session('not a session')['ok'])
        ytm.suspend_session(True)
        with patch.object(ytm,'_innertube') as api:
            self.assertFalse(ytm.connect_web_session(COOKIE)['ok'])
            api.assert_not_called()
        self.assertFalse(ytm.allow_account_media(True))

    def test_candidate_auth_headers_not_forwarded_on_redirect(self):
        candidate = ytm._parse_session_text(COOKIE)
        with patch.object(ytm,'_force_ipv4'), patch.object(ytm,'_yt_config',return_value={'key':'K','version':'2.test'}), patch.object(urllib.request,'urlopen') as urlopen:
            urlopen.return_value.__enter__.return_value.read.return_value = b'{}'
            urlopen.return_value.__enter__.return_value.headers = {}
            ytm._innertube('account/accounts_list',{},candidate=candidate)
            request = urlopen.call_args.args[0]
            self.assertIn('SYNTHETIC_TEST',request.get_header('Cookie'))
            self.assertNotIn('Cookie',request.headers)
            self.assertNotIn('Authorization',request.headers)
            self.assertIn('Cookie',request.unredirected_hdrs)
            self.assertIn('Authorization',request.unredirected_hdrs)
            self.assertFalse(ytm.login_status()['session_present'])

    def test_verified_unlock_rechecks_account(self):
        self.assertFalse(ytm.login_status()['logged_in'])
        with patch.object(ytm,'_innertube',return_value={}):
            self.assertFalse(youfish.youtube_restore_verified_vault(COOKIE)['ok'])
        self.assertFalse(ytm.login_status()['logged_in'])
        with patch.object(ytm,'_innertube',return_value=ACCOUNT):
            self.assertTrue(youfish.youtube_restore_verified_vault(COOKIE)['ok'])
        self.assertEqual(ytm.selected_account()['name'],'Example channel')
        self.assertEqual(ytm.playback_cookies(),'')

    def test_account_media_opt_in_is_restored_only_for_a_verified_saved_session(self):
        self.assertTrue(youfish.set_youtube_vault_flags(True, False, 1, False)['ok'])
        with patch.object(ytm, '_innertube', return_value=ACCOUNT):
            self.assertFalse(youfish.youtube_restore_verified_vault(COOKIE)['account_media'])
            self.assertTrue(youfish.youtube_allow_account_media(True)['account_media'])
            with patch.object(youfish, '_atomic_write_json', side_effect=OSError('disk full')):
                self.assertEqual(youfish.youtube_allow_account_media(False), {'ok': False, 'account_media': True})
            ytm._session_cookies, ytm._session_media_allowed = None, False
            with patch.object(ytm, '_innertube', return_value={}):
                self.assertFalse(youfish.youtube_restore_verified_vault(COOKIE)['ok'])
                self.assertEqual(ytm.playback_cookies(), '')
            self.assertTrue(youfish.youtube_restore_verified_vault(COOKIE)['account_media'])
            self.assertFalse(youfish.youtube_suspend_session(True)['account_media'])
            self.assertEqual(ytm.playback_cookies(), '')
            self.assertTrue(youfish.youtube_suspend_session(False)['account_media'])
            self.assertFalse(youfish.youtube_allow_account_media(False)['account_media'])
            self.assertFalse(youfish.youtube_restore_verified_vault(COOKIE)['account_media'])
            self.assertTrue(youfish.youtube_allow_account_media(True)['account_media'])
            self.assertTrue(youfish.set_youtube_vault_flags(True, True)['ok'])
            self.assertFalse(youfish.youtube_restore_verified_vault(COOKIE)['account_media'])

    def test_corrupt_and_symlinked_profile_storage(self):
        db = self.root/'cookies.sqlite'
        db.write_text('not sqlite')
        self.assertFalse(web.connect(str(self.root))['ok'])
        db.unlink()
        marker = self.root/'.tubefish-connect'
        marker.rename(self.root/'other')
        marker.symlink_to(self.root/'other')
        self.assertFalse(web.connect(str(self.root))['ok'])

    def test_missing_or_unusable_browser_profile(self):
        self.assertFalse(youfish.youtube_connect_web_profile(str(self.root))['ok'])
        self.jar([('PREF','not_signed_in','.youtube.com','/',4102444800,1)])
        with patch.object(ytm,'_innertube') as api:
            self.assertFalse(web.connect(str(self.root))['ok'])
            api.assert_not_called()


if __name__ == '__main__':
    unittest.main()
