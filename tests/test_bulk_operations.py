"""Bulk operations and saved-session guard regressions; no network or live Secrets service."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'python'))
import youfish

A, B, C = 'abcdefghijk', 'bcdefghijkl', 'cdefghijklm'


class BulkOperations(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.path = Path(self.temp.name)
        p = patch.object(youfish, '_data_dir', return_value=self.temp.name)
        p.start()
        self.addCleanup(p.stop)

    def write(self, name, value):
        (self.path / name).write_text(json.dumps(value))

    def test_batch_playlist_add_deduplicates_and_rejects_private_urls(self):
        self.write('playlists.json', [{'id':'local','kind':'local','items':[{'id':A}]},
                                      {'id':'mirror','kind':'youtube','items':[]}])
        rows = [{'id':A}, {'id':B, 'title':'B'}, {'id':B},
                {'id':'https://example.org/watch?v=secret'}]
        result = youfish.bulk_library('add_playlist', rows, 'local')
        self.assertEqual(result, {'ok':False,'done':3,'failed':1})
        self.assertEqual([r['id'] for r in youfish.get_playlist('local')['playlist']['items']], [A,B])
        self.assertFalse(youfish.bulk_library('add_playlist',[{'id':C}],'mirror')['ok'])
        self.assertFalse(youfish.bulk_library('remove_playlist',[{'id':A}],'mirror')['ok'])
        self.assertTrue(youfish.bulk_library('remove_playlist',[{'id':A}],'local')['ok'])
        self.assertEqual([r['id'] for r in youfish.get_playlist('local')['playlist']['items']], [B])
        self.assertTrue(youfish.bulk_library('delete_playlists',[{'id':'mirror'}])['ok'])
        self.assertEqual([r['id'] for r in youfish.list_playlists()],['local'])

    def test_unsubscribe_uses_exact_provider_and_instance(self):
        self.write('subscriptions.json',[{'id':'y','name':'Y'},{'id':'z','name':'Z'}])
        peers=[{'source':'peertube','creator':'x','instance':'https://one.example/'},
               {'source':'peertube','creator':'x','instance':'https://two.example'}]
        self.write('settings.json',{'source_follows':peers,'untouched':True})
        result=youfish.bulk_library('unsubscribe',[{'source':'youtube','creator':'y'},
                    {'source':'peertube','creator':'x','instance':'https://one.example'}])
        self.assertTrue(result['ok'])
        self.assertEqual([r['id'] for r in youfish.list_subscriptions()],['z'])
        self.assertEqual(youfish.get_settings()['source_follows'],[peers[1]])
        self.assertTrue(youfish.get_settings()['untouched'])
        # Idempotent removal must not accidentally re-subscribe.
        youfish.bulk_library('unsubscribe',[{'source':'youtube','creator':'y'}])
        self.assertEqual([r['id'] for r in youfish.list_subscriptions()],['z'])

    def test_selected_history_deletion_leaves_other_entries(self):
        self.write('watch_history.json',{A:{'ti':'A'},B:{'ti':'B'},C:{'ti':'C'}})
        self.assertTrue(youfish.bulk_library('remove_history',[{'id':A},{'id':C}])['ok'])
        self.assertEqual(list(youfish.watch_state()),[B])

    def test_downloads_separate_audio_video_identity_and_report_failures(self):
        rows=[{'id':A,'kind':'audio'},{'id':A,'kind':'video'}]
        with patch.object(youfish,'delete_download',side_effect=[{'ok':True},{'ok':False}]) as delete:
            self.assertEqual(youfish.bulk_library('delete_downloads',rows),{'ok':False,'done':1,'failed':1})
            self.assertEqual([c.args for c in delete.call_args_list],[(A,'audio'),(A,'video')])
        with patch.object(youfish,'queue_download',return_value={'ok':True}) as enqueue:
            self.assertEqual(youfish.bulk_library('video',[{'id':A},{'id':'https://example.org/secret?key=1'}])['done'],1)
            enqueue.assert_called_once_with(A,'','video')

    def test_download_jobs_use_keys_not_positions(self):
        with patch.object(youfish,'queue_action',side_effect=[{'ok':True},{'ok':False}]) as action:
            result=youfish.bulk_library('remove_jobs',[{'key':'old'},{'key':'active'}])
            self.assertEqual(result['failed'],1)
            self.assertEqual([c.args for c in action.call_args_list],[('old','remove'),('active','remove')])

    def test_invalid_and_failed_operations_do_not_report_success(self):
        self.assertFalse(youfish.bulk_library('unknown',[{'id':A}])['ok'])
        self.assertFalse(youfish.bulk_library('video',[])['ok'])
        self.assertFalse(youfish.bulk_library('video',['bad'])['ok'])
        self.write('playlists.json',[{'id':'local','kind':'local','items':[{'id':A}]}])
        with patch.object(youfish,'_atomic_write_json',side_effect=OSError('disk full')):
            self.assertFalse(youfish.bulk_library('remove_playlist',[{'id':A}],'local')['ok'])
        self.assertEqual(youfish.get_playlist('local')['playlist']['items'],[{'id':A}])

    def test_vault_flags_are_atomic_and_nonsecret(self):
        self.write('settings.json', {'other': 3})
        self.assertTrue(youfish.set_youtube_vault_flags(True,False)['ok'])
        self.assertNotIn('youtube_saved_session_slot', youfish.get_settings())
        self.assertTrue(youfish.set_youtube_vault_flags(True, False, 1, True)['ok'])
        with patch.object(youfish, '_atomic_write_json', side_effect=OSError('disk full')):
            self.assertFalse(youfish.set_youtube_vault_flags(True, False, 2, True)['ok'])
        settings = youfish.get_settings()
        self.assertEqual(settings['youtube_saved_session_slot'], 1)
        self.assertTrue(settings['youtube_account_media'])
        self.assertTrue(youfish.set_youtube_vault_flags(True, True)['ok'])
        actual=json.loads((self.path/'settings.json').read_text())
        self.assertEqual(actual, {'other': 3, 'remembered_session': True, 'youtube_saved_session_blocked': True,
                                  'youtube_saved_session_slot': 1, 'youtube_account_media': False})
        with patch.object(youfish,'_atomic_write_json',side_effect=OSError('disk full')):
            self.assertFalse(youfish.set_youtube_vault_flags(False, False, 0)['ok'])
        self.assertEqual(json.loads((self.path/'settings.json').read_text()),actual)

    def test_watch_updates(self):
        with patch.object(youfish,'set_watched',return_value={'ok':True}) as watch:
            self.assertTrue(youfish.bulk_library('watched',[{'id':A,'title':'A','uploader':'C'}])['ok'])
            watch.assert_called_once_with(A,True,'A','C')


class UIContracts(unittest.TestCase):
    def test_all_supported_lists_share_the_selection_controller(self):
        for name in ('HomePage','SearchPage','ChannelPage','TubeCreatorPage','PlaylistPage','PlaylistsPage',
                     'HistoryPage','SubscriptionsPage','DownloadsPage','TubePlayQueuePage','TubeDownloadQueuePage'):
            text=(ROOT/'qml/pages'/f'{name}.qml').read_text()
            self.assertIn('TubeSelection {',text,name)
            self.assertIn('TubeSelectionBar {',text,name)
            self.assertIn('selectionBar.height',text,name)
            self.assertIn('bulkSelection.toggle(',text,name)
            self.assertIn('onPrivateSessionChanged',text,name)

    def test_session_remembered_by_default_without_automatic_prompt(self):
        account=(ROOT/'qml/pages/TubeAccountsPage.qml').read_text()
        self.assertIn('qsTr("Stay signed in")',account)
        self.assertIn('checked:true',account)
        app=(ROOT/'qml/harbour-tubefish.qml').read_text()
        fn=app[app.index('function tryStartupRestore()'):app.index('function forgetAccount()')]
        self.assertIn('backend.settingsLoaded',fn)
        self.assertIn('backend.savedSessionBlocked',fn)
        self.assertIn('vault.restoreQuietly(backend.savedSessionSlot)',fn)
        self.assertNotIn('vault.restore(',fn)
        self.assertIn('backend.blockSavedSession(true,',app)
        cpp=(ROOT/'src/sessionvault.cpp').read_text()
        self.assertIn('SecretManager::PreventInteraction',cpp)
        self.assertIn('SecretManager::OwnerOnlyMode',cpp)
        self.assertIn('SecretManager::DeviceLockVerifyLock',cpp)
        self.assertIn('youtube-session.v1',cpp)


if __name__=='__main__':
    unittest.main()
