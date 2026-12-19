"""Offline settings tests; Gecko and Secrets runtime need target validation."""
import sys
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'python'))
import youfish

class InterfacePreferences(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup)
        p=patch.object(youfish,'_data_dir',return_value=self.tmp.name);p.start();self.addCleanup(p.stop)

    def test_defaults_and_persistence(self):
        defaults=youfish.get_settings()
        self.assertEqual(defaults['ui_canvas'],'ambience')
        self.assertEqual(defaults['ui_icon_style'],'sailfish')
        self.assertEqual(defaults['peertube_instance'],'https://peertube.org')
        self.assertTrue(defaults['web_block_third_party'])
        self.assertTrue(defaults['web_tracking_protection'])
        values={'ui_icon_style':'original','ui_canvas':'ambience','ui_density':'comfortable','ui_text':'large','ui_icons':'small','web_block_third_party':False,'web_tracking_protection':False,'web_do_not_track':False,'default_search_source':'peertube','double_tap_seek':False,'queue_autoplay':False}
        for key,value in values.items():
            r=youfish.set_interface_preference(key,value)
            self.assertTrue(r['ok']);self.assertEqual(r['settings'][key],value)
        for key,value in values.items(): self.assertEqual(youfish.get_settings()[key],value)
        self.assertEqual(Path(youfish._settings_path()).stat().st_mode & 0o777,0o600)

    def test_icon_style_switch_preserves_other_preferences(self):
        self.assertTrue(youfish.set_interface_preference('ui_icons','large')['ok'])
        for style in ('original','sailfish','original'):
            result=youfish.set_interface_preference('ui_icon_style',style)
            self.assertTrue(result['ok'])
            settings=youfish.get_settings()
            self.assertEqual(settings['ui_icon_style'],style)
            self.assertEqual(settings['ui_icons'],'large')

    def test_saved_plain_surface_survives_new_default(self):
        self.assertTrue(youfish.set_interface_preference('ui_canvas','editorial')['ok'])
        self.assertEqual(youfish.get_settings()['ui_canvas'],'editorial')
        self.assertTrue(youfish.set_interface_preference('ui_text','large')['ok'])
        self.assertEqual(youfish.get_settings()['ui_canvas'],'editorial')

    def test_explicit_peertube_choices_override_the_default_server(self):
        for server in ('https://video.example.org', ''):
            youfish.set_setting('peertube_instance', server)
            self.assertEqual(youfish.get_settings()['peertube_instance'], server)

    def test_invalid_settings_do_not_change_disk(self):
        for key,value in [('ui_canvas','red'),('ui_icon_style','custom'),('ui_icon_style',None),('ui_density',None),('web_do_not_track',1),('unrelated','value')]:
            self.assertFalse(youfish.set_interface_preference(key,value)['ok'])
        self.assertFalse(Path(youfish._settings_path()).exists())

    def test_failed_save_retains_previous_value(self):
        self.assertTrue(youfish.set_interface_preference('ui_text','large')['ok'])
        with patch.object(youfish,'_atomic_write_json',side_effect=OSError):
            self.assertFalse(youfish.set_interface_preference('ui_text','small')['ok'])
        self.assertEqual(youfish.get_settings()['ui_text'],'large')

if __name__=='__main__':unittest.main()
