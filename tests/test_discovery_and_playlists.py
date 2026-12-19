"""Portable tests of search, playlist context and login handoff; no live credentials."""
import json
import sys
import types
import unittest
from pathlib import Path
from unittest.mock import patch
from urllib.parse import urlsplit, parse_qs

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'python'))
import tubefish_sources as sources
import youfish

UUID = '9c9de5e8-0a1e-484a-b099-e80766180a6d'


class GlobalPeerTube(unittest.TestCase):
    def test_default_index_video_discovery_and_follow_origin(self):
        item = {'uuid': UUID, 'name': 'Seminar', 'duration': 123,
                'url': 'https://video.example.org/videos/watch/' + UUID,
                'thumbnailPath': '/static/thumbnails/example.jpg',
                'channel': {'name': 'seminars', 'host': 'video.example.org', 'displayName': 'Seminars'}}
        with patch.object(sources, '_get_json', return_value={'data': [item]}) as get:
            reply = sources.search_results('peertube', 'seminar', '', 16)
            self.assertTrue(reply['ok'], reply)
            row = reply['items'][0]
            self.assertEqual(row['id'], item['url'])
            self.assertEqual(row['instance'], 'https://video.example.org')
            self.assertEqual(row['channel_id'], 'seminars')
            self.assertEqual(row['thumbnail'], sources.PEER_SEARCH_INDEX + item['thumbnailPath'])
            request = urlsplit(get.call_args.args[0])
            self.assertEqual(request.netloc, 'sepiasearch.org')
            self.assertEqual(request.path, '/api/v1/search/videos')
            self.assertEqual(parse_qs(request.query)['start'], ['15'])
            self.assertNotIn('searchTarget', parse_qs(request.query))
            self.assertEqual(get.call_count, 1)
            sources.search_results('peertube', row['channel_id'], row['instance'], creator=True)
            request = urlsplit(get.call_args.args[0])
            self.assertEqual(request.netloc, 'video.example.org')
            self.assertEqual(request.path, '/api/v1/video-channels/seminars/videos')

    def test_global_channels_are_instance_scoped(self):
        rows = [{'name': 'seminars', 'host': host, 'displayName': host}
                for host in ['one.example.org', 'two.example.org', 'one.example.org', '127.0.0.1']]
        with patch.object(sources, '_get_json', return_value={'data': rows}) as get:
            reply = sources.search_channels('peertube', 'seminars')
            self.assertTrue(reply['ok'], reply)
            self.assertEqual([r['instance'] for r in reply['items']], ['https://one.example.org', 'https://two.example.org'])
            self.assertEqual([r['channel_id'] for r in reply['items']], ['seminars', 'seminars'])
            self.assertEqual(len({r['id'] for r in reply['items']}), 2)
            self.assertEqual(urlsplit(get.call_args.args[0]).path, '/api/v1/search/video-channels')
            get.assert_called_once()

    def test_invalid_global_records_do_not_create_requests(self):
        unsafe = ['http://example.org/w/' + UUID, 'https://127.0.0.1/w/' + UUID,
                  'https://user:pw@example.org/w/' + UUID, 'https://sepiasearch.org/w/' + UUID,
                  'https://example.org/not-a-video', 'https://example.org/w/' + UUID + '?private=1']
        rows = [{'uuid': UUID, 'url': address} for address in unsafe]
        rows.append({'uuid': UUID, 'url': 'https://video.example.org/w/' + UUID,
                     'thumbnailUrl': 'https://unrelated.example/track'})
        with patch.object(sources, '_get_json', return_value={'data': rows}) as get:
            result = sources.search_results('peertube', 'seminar')
            self.assertTrue(result['ok'])
            self.assertEqual(len(result['items']), 1)
            self.assertEqual(result['items'][0]['thumbnail'], '')
            get.assert_called_once()

    def test_error_is_short_and_no_fallback_broadcast(self):
        with patch.object(sources, '_get_json', side_effect=OSError('internal diagnostic')) as get:
            self.assertEqual(sources.search_results('peertube', 'seminar'),
                             {'ok': False, 'error': 'Search failed. Try again.'})
            get.assert_called_once()


class YouTubePlaylists(unittest.TestCase):
    def test_search_uses_playlist_filter_and_keeps_playlist_rows(self):
        playlist = 'PL' + 'a' * 32
        channel = 'UC' + 'b' * 22
        fixture = {'entries': [
            {'id': playlist, 'title': 'Seminars', 'channel': 'University', 'channel_id': channel,
             'ie_key': 'YoutubeTab', 'playlist_count': 8},
            {'id': 'a' * 11, 'title': 'Video', 'ie_key': 'Youtube'},
            {'id': channel, 'title': 'Channel', 'ie_key': 'YoutubeTab'},
            {'id': 'PL' + 'x' * 32, 'title': 'Unrelated', 'ie_key': 'Other'}]}
        proc = types.SimpleNamespace(returncode=0, stdout=json.dumps(fixture), stderr='')
        with patch.object(youfish, '_ytdlp_path', return_value='/fake/yt-dlp'), \
                patch.object(youfish, '_search_innertube') as fast, \
                patch.object(youfish, '_ytdlp_run', return_value=proc) as run:
            result = youfish.search('economic theory', 4, 'playlist', 5)
            self.assertTrue(result['ok'], result)
            self.assertEqual(result['kind'], 'playlist')
            self.assertEqual(len(result['items']), 1)
            row = result['items'][0]
            self.assertEqual((row['id'], row['type'], row['count'], row['channel_id']), (playlist, 'playlist', 8, channel))
            argv = run.call_args.args[1]
            self.assertEqual(argv[argv.index('--playlist-items') + 1], '5:8')
            self.assertEqual(parse_qs(urlsplit(argv[-1]).query)['sp'], ['EgIQAw=='])
            fast.assert_not_called()

    def test_channel_id_propagates_from_both_search_engines(self):
        channel = 'UC' + 'b' * 22
        video = {'id': 'a' * 11, 'title': 'Lecture', 'channel_id': channel, 'channel': 'University'}
        self.assertEqual(youfish._it_list_video(video, 0)['channel_id'], channel)
        self.assertEqual(youfish._video_entry(video)['channel_id'], channel)


class UIContracts(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text()

    def test_channel_and_playlist_rows_use_shared_controls(self):
        for name in ('ChannelPage', 'PlaylistPage'):
            qml = self.read('qml/pages/' + name + '.qml')
            self.assertIn('TubeVideoMetadata {', qml)
            self.assertIn(': "more"; label:', qml)
            self.assertIn('app.videoActions(', qml)
            self.assertNotIn('right: overflow.left', qml)
            self.assertNotIn('menu: ContextMenu', qml)

    def test_history_row_reserves_room_for_wrapped_metadata(self):
        qml = self.read('qml/pages/HistoryPage.qml')
        self.assertIn('TubeVideoMetadata {', qml)
        self.assertIn('byline: model.channel', qml)
        self.assertIn('Math.max(thumbH, rowMetadata.implicitHeight', qml)

    def test_submit_and_playlist_navigation(self):
        search = self.read('qml/pages/SearchPage.qml')
        self.assertIn('id: submitSearch', search)
        self.assertIn('onClicked: page.runSearch(searchField.text)', search)
        self.assertIn('key:"playlist"', search)
        self.assertIn('onChosen: page.chooseKind(key)', search)
        self.assertIn('else if (item.isPlaylist) pageStack.push', search)
        self.assertIn('page.lastQuery = ""', search)
        menu = self.read('qml/pages/TubeVideoActionsPage.qml')
        self.assertIn('if (v.returnToPlaylist) {', menu)
        self.assertIn('pageStack.currentPage.videoId === v.id', menu)
        self.assertIn('ytRef:v.playlistRef', menu)
        self.assertIn('playlistId:v.localPlaylist', menu)
        self.assertIn('qsTr("View channel")', menu)
        self.assertIn('qsTr("Channel playlists")', menu)
        self.assertIn('sourceRecord.playlistRef', self.read('qml/pages/VideoPage.qml'))

    def test_crashed_browser_requires_explicit_consent(self):
        source = self.read('src/youtubeweblogin.cpp')
        finish = source[source.index('void YoutubeWebLogin::finish'):source.index('QString YoutubeLoginWindow::trustedHost')]
        self.assertIn('!m_cancelled && !m_timedOut && confirmed', finish)
        self.assertIn('receipt.read(9) == QByteArray("connect\\n")', finish)
        self.assertIn('status == QProcess::CrashExit', finish)
        self.assertIn('validProfile(m_profile->path())', finish)
        self.assertIn('emit profileReady', finish)
        self.assertLess(finish.index('&& confirmed'), finish.index('emit profileReady'))
        self.assertNotIn('QOverload', source)
        handoff = self.read('python/youtube_web_login.py')
        self.assertIn('marker.read_bytes() != b\'connect\\n\'', handoff)
        self.assertIn('ytm.connect_web_session(', handoff)

    def test_sign_in_window_is_destroyed_before_engine_shutdown(self):
        source = self.read('src/youtubeweblogin.cpp')
        closing = source[source.index('QObject::connect(&controller, &YoutubeLoginWindow::closing'):]
        self.assertLess(closing.index('view->close();'), closing.index('view.reset();'))
        self.assertLess(closing.index('view.reset();'), closing.index('webEngine->stopEmbedding();'))
        self.assertIn('QTimer::singleShot(5000, &application', closing)
        self.assertIn('::_exit(loginResult());', closing)
        self.assertIn('contextDestroyed', closing)
        main = self.read('qml/harbour-tubefish.qml').split('onProfileReady: {', 1)[1]
        self.assertLess(main.index('app.activate()'), main.index('backend.connectWebProfile('))


if __name__ == '__main__':
    unittest.main()
