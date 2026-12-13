import os, sys
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "python")))
import unittest
from unittest.mock import patch
from urllib.parse import urlsplit, parse_qs
import tubefish_sources as s

class Sources(unittest.TestCase):
    def test_peertube_selected_origin_only(self):
        data = {'data': [{'uuid':'9c9de5e8-0a1e-484a-b099-e80766180a6d','name':'Lecture','duration':50,'channel':{'displayName':'University'},'thumbnailPath':'https://evil.example/track'}]}
        with patch.object(s, '_get_json', return_value=data) as get:
            records=s.search('peertube','economics','https://video.example.org')
        get.assert_called_once()
        u=urlsplit(get.call_args.args[0]); self.assertEqual(u.netloc,'video.example.org'); self.assertEqual(parse_qs(u.query)['searchTarget'],['local'])
        self.assertEqual(records[0]['provider'],'peertube'); self.assertEqual(records[0]['thumbnail'],''); self.assertEqual(records[0]['duration'],50)

    def test_dailymotion(self):
        with patch.object(s,'_get_json',return_value={'list':[{'id':'x7xy','title':'Movie','duration':20,'owner.screenname':'Films'}]}) as get:
            result=s.search('dailymotion','my movie')
        get.assert_called_once(); self.assertEqual(urlsplit(get.call_args.args[0]).netloc,'api.dailymotion.com')
        self.assertEqual(result[0]['url'],'https://www.dailymotion.com/video/x7xy')

    def test_archive(self):
        with patch.object(s,'_get_json',return_value={'response':{'docs':[{'identifier':'old-film','title':'Film','creator':['A','B']},{'identifier':'../a'}]}}) as get:
            result=s.search('archive','film "name"')
        get.assert_called_once(); self.assertIn('mediatype:movies',parse_qs(urlsplit(get.call_args.args[0]).query)['q'][0]); self.assertEqual(len(result),1)
        self.assertEqual(result[0]['channel'],'A, B')

    def test_reject_unsupported_empty_and_unsafe(self):
        with patch.object(s,'_get_json') as get:
            for source,query,instance in [('all','a',''),('vimeo','a',''),('archive','',''),('peertube','a','http://example.org'),('peertube','a','https://127.0.0.1'),('peertube','a','https://user:pw@host.example'),('peertube','a','https://host.example/a'),('peertube','a','https://host.local')]:
                with self.assertRaises(ValueError): s.search(source,query,instance)
            get.assert_not_called()

    def test_creator_feeds_use_selected_source_and_handle(self):
        data = {'data':[{'uuid':'9c9de5e8-0a1e-484a-b099-e80766180a6d','name':'Video','channel':{'name':'lectures','host':'remote.example','displayName':'Lectures'}}]}
        with patch.object(s,'_get_json',return_value=data) as get:
            row=s.search('peertube','lectures','https://video.example.org')[0]
            self.assertEqual(row['creator_key'],'lectures@remote.example')
            s.search('peertube',row['creator_key'],'https://video.example.org',limit=15,start=15,creator=True)
            u=urlsplit(get.call_args.args[0]); self.assertEqual(u.netloc,'video.example.org')
            self.assertIn('/video-channels/lectures%40remote.example/videos',u.path)
            self.assertEqual(parse_qs(u.query)['start'],['15'])
            with self.assertRaises(ValueError): s.search('peertube','../x','https://video.example.org',creator=True)
        with patch.object(s,'_get_json',return_value={'list':[{'id':'x7xy','owner.id':'xowner'}]}) as get:
            row=s.search('dailymotion','movies')[0]; self.assertEqual(row['creator_key'],'xowner')
            s.search('dailymotion','xowner',creator=True)
            self.assertEqual(urlsplit(get.call_args.args[0]).path,'/user/xowner/videos')
            with self.assertRaises(ValueError): s.search('dailymotion','../x',creator=True)
        with patch.object(s,'_get_json',return_value={'response':{'docs':[{'identifier':'movie','creator':'Archive Artist'}]}}) as get:
            row=s.search('archive','movie')[0]; self.assertEqual(row['creator_key'],'Archive Artist')
            s.search('archive',row['creator_key'],creator=True)
            self.assertIn('creator:"Archive Artist"',parse_qs(urlsplit(get.call_args.args[0]).query)['q'][0])
    def test_no_automatic_redirect(self):
        self.assertIsNone(s._NoRedirect().redirect_request(None,None,302,'',{},'https://other.example'))

if __name__=='__main__': unittest.main()
