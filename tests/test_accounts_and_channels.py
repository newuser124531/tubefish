import os
import sys
import unittest
from pathlib import Path
from unittest.mock import patch
from urllib.parse import urlsplit, parse_qs
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'python')))
import tubefish_accounts as a
import tubefish_sources as s

ORIGIN='https://video.example.org'

class Accounts(unittest.TestCase):
    def tearDown(self):
        a.logout()

    def test_explicit_post_and_bearer(self):
        with patch.object(a.request, 'build_opener') as op:
            op.return_value.open.return_value.__enter__.return_value.read.return_value=b'{"ok":true}'
            self.assertEqual(a._call(ORIGIN,'/api/v1/users/token',{'username':'alice','password':'demo&+'}),{'ok':True})
            req=op.return_value.open.call_args.args[0]
            self.assertEqual(req.full_url,ORIGIN+'/api/v1/users/token')
            self.assertEqual(parse_qs(req.data.decode())['password'],['demo&+'])
            self.assertIsNone(req.get_header('Authorization'))
            a._call(ORIGIN,'/api/v1/users/me/subscriptions',token='valid-demo-token')
            req=op.return_value.open.call_args.args[0]
            self.assertEqual(req.get_header('Authorization'),'Bearer valid-demo-token')
            self.assertIsNone(req.data)
            for origin,path,token in [('http://example.org','/api/v1/a',None),(ORIGIN,'//other.example',None),(ORIGIN,'/api/v1/a','bad\r\nheader')]:
                with self.assertRaises(ValueError): a._call(origin,path,token=token)

    def test_login_import_and_logout(self):
        with patch.object(a,'_call',side_effect=[{'client_id':'client','client_secret':'secret'},{'access_token':'demo-token','expires_in':60},{'total':3,'data':[{'name':'alice','host':'video.example.org','displayName':'Alice'},{'name':'alice','host':'video.example.org'},{'name':'bob','host':'remote.example'}]}]) as call:
            result=a.login(ORIGIN,' user ','password')
            self.assertEqual(result,{'ok':True,'instance':ORIGIN})
            self.assertEqual(call.call_args_list[1].args[2]['username'],'user')
            self.assertNotIn('token',result)
            rows=a.subscriptions()['items']
            self.assertEqual([r['creator'] for r in rows],['alice','bob@remote.example'])
            self.assertEqual(call.call_args.args[0],ORIGIN)
            self.assertEqual(call.call_args.kwargs['token'],'demo-token')
            self.assertEqual(a.logout(),{'ok':True})
            self.assertFalse(a.subscriptions()['ok'])
            self.assertEqual(call.call_count,3)

    def test_invalid_credentials_expired_and_remote_failure(self):
        with patch.object(a,'_call') as call:
            self.assertFalse(a.login('http://video.example.org','u','p')['ok'])
            self.assertFalse(a.login(ORIGIN,'','p')['ok'])
            call.assert_not_called()
            call.side_effect=[{'client_id':'client','client_secret':'secret'},{'access_token':'demo','expires_in':0}]
            self.assertFalse(a.login(ORIGIN,'u','p')['ok'])
            self.assertIsNone(a._session)
            call.side_effect=OSError('do not disclose me')
            self.assertNotIn('disclose',a.login(ORIGIN,'u','p')['error'])
        a._session={'origin':ORIGIN,'token':'demo','expires':0}
        with patch.object(a,'_call') as call:
            self.assertTrue(a.subscriptions()['expired'])
            call.assert_not_called()

class Channels(unittest.TestCase):
    def test_peer_search_scope_and_deduplication(self):
        with patch.object(s,'_get_json',return_value={'data':[{'name':'alice','host':'remote.example','displayName':'Alice'},{'name':'alice','host':'remote.example'},{'name':'../invalid'}]}) as get:
            result=s.search_channels('peertube','alice',ORIGIN,start=16)
            self.assertTrue(result['ok'])
            self.assertEqual(len(result['items']),1)
            row=result['items'][0]
            self.assertEqual((row['channel_id'],row['instance'],row['type']),('alice@remote.example',ORIGIN,'channel'))
            req=urlsplit(get.call_args.args[0]); self.assertEqual(req.netloc,'video.example.org')
            self.assertEqual(parse_qs(req.query)['start'],['15'])
            self.assertEqual(parse_qs(req.query)['searchTarget'],['local'])
        self.assertIsNone(s.peer_channel({'name':'alice','host':'remote.example/path'},ORIGIN))
        self.assertFalse(s.search_channels('peertube','',ORIGIN)['ok'])
        self.assertFalse(s.search_channels('vimeo','x')['ok'])

    def test_dailymotion_creators_and_public_metadata(self):
        with patch.object(s,'search',return_value=[{'creator_key':'user1','channel':'Creator'},{'creator_key':'user1','channel':'Creator'}]) as search:
            self.assertEqual(s.search_channels('dailymotion','movie')['items'][0]['channel_id'],'user1')
            self.assertEqual(search.call_count,1)
        self.assertEqual(s.public_creator('https://www.dailymotion.com/video/x123',{'uploader_id':'user1'})['creator_key'],'user1')
        self.assertEqual(s.public_creator('https://archive.org/details/film',{'creator':'Film Archive'})['provider'],'archive')
        self.assertEqual(s.public_creator('https://example.org/movie',{'channel_id':'unknown'}),{})

    def test_packaging_and_dispatch(self):
        root=Path(__file__).resolve().parents[1]
        desktop=(root/'harbour-tubefish.desktop').read_text()
        for name in ['youtube.com','www.youtube.com','m.youtube.com','youtu.be']:
            self.assertIn('x-url-handler/'+name,desktop)
        spec=(root/'rpm/harbour-tubefish.spec').read_text()
        self.assertIn('update-desktop-database',spec)
        inbox=(root/'src/urlinbox.h').read_text()
        self.assertIn('openUrl(const QStringList &urls)',inbox)
        self.assertIn('openUrl(const QString &url)',inbox)

if __name__=='__main__': unittest.main()
