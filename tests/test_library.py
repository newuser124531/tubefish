"""Offline redesign regressions; no native runtime or live provider access."""
import sys
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'python'))
import youfish
class Library(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup)
        p=patch.object(youfish,'_data_dir',return_value=self.tmp.name);p.start();self.addCleanup(p.stop)
    def test_watch_later_toggle_is_durable_and_distinct(self):
        custom=youfish.create_playlist('Watch later')['id']
        a=youfish.toggle_watch_later('abcdefghijk','Example','Channel',60)
        self.assertTrue(a['saved'])
        saved=next(x for x in a['playlists'] if x['role']=='watch_later')
        self.assertNotEqual(saved['id'],custom)
        self.assertEqual(saved['item_ids'],['abcdefghijk'])
        self.assertEqual(youfish.get_playlist(saved['id'])['playlist']['items'][0]['title'],'Example')
        self.assertFalse(youfish.toggle_watch_later('https://example.org/private?token=x')['ok'])
        self.assertFalse(youfish.toggle_watch_later('abcdefghijk')['saved'])
        self.assertEqual(youfish.get_playlist(saved['id'])['playlist']['items'],[])
        self.assertEqual(youfish.get_playlist(custom)['playlist']['items'],[])
    def test_failed_save_does_not_replace_existing_collection(self):
        youfish.toggle_watch_later('abcdefghijk')
        with patch.object(youfish,'_atomic_write_json',side_effect=OSError):
            self.assertFalse(youfish.toggle_watch_later('bcdefghijkl')['ok'])
        self.assertEqual(youfish.list_playlists()[0]['item_ids'],['abcdefghijk'])
    def test_history_filter_before_page_and_sort(self):
        import json
        (Path(self.tmp.name)/'watch_history.json').write_text(json.dumps({'abcdefghijk':{'ti':'Zeta lecture','ch':'Economics'},'bcdefghijkl':{'ti':'Alpha lecture','ch':'Economics'},'cdefghijklm':{'ti':'Other'}}))
        self.assertEqual([x['id'] for x in youfish.watch_history(1,1,{'query':'economics','key':'name','ascending':True})],['bcdefghijkl'])
        self.assertEqual([x['id'] for x in youfish.watch_history(2,1,{'query':'economics','key':'name','ascending':True})],['abcdefghijk'])
        self.assertEqual([x['id'] for x in youfish.watch_history(1,3,{'ascending':True})],['abcdefghijk','bcdefghijkl','cdefghijklm'])
if __name__=='__main__':unittest.main()
