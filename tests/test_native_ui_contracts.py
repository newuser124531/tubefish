"""Portable structural regressions; device tests still required for rendering/DBus."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return (ROOT / path).read_text(encoding='utf-8')


class UIAndDispatch(unittest.TestCase):
    def test_metadata_no_cross_parent_anchor(self):
        for name in ('SearchPage', 'HomePage', 'TubeCreatorPage', 'TubePlayQueuePage'):
            source = read('qml/pages/' + name + '.qml')
            self.assertIn('TubeVideoMetadata {', source, name)
            self.assertNotIn('right: overflow.left', source, name)
            self.assertNotIn('right:overflow.left', source, name)
            self.assertIn('overflow.width', source, name)
        metadata = read('qml/pages/TubeVideoMetadata.qml')
        self.assertEqual(metadata.count('width: metadata.width'), 3)
        self.assertEqual(metadata.count('Math.ceil(contentHeight)'), 3)
        self.assertIn('height: implicitHeight', metadata)
        self.assertIn('maximumLineCount: 2', metadata)
        self.assertIn('Text.PlainText', metadata)

    def test_metadata_shipped_and_checked(self):
        self.assertIn('qml/pages/TubeVideoMetadata.qml', read('harbour-tubefish.pro'))
        workflow = read('.github/workflows/rpm.yml')
        self.assertIn('git ls-files qml', workflow)
        self.assertIn('grep -Fxq', workflow)

    def test_webview_load_not_gated_by_settings(self):
        qml = read('qml/auth/YouTubeLogin.qml')
        self.assertIn('url: "https://www.youtube.com/"', qml)
        self.assertIn('YouTube did not load', qml)
        self.assertIn('WebEngine.initialized', qml)
        self.assertIn('browser.loadProgress', qml)
        self.assertIn('tubeLoginController.canConnect(browser.url)', qml)
        cpp = read('src/youtubeweblogin.cpp')
        self.assertIn('SailfishOS::WebEngine::initialize(profile);', cpp)
        self.assertNotIn('QOverload', cpp)
        self.assertIn('SailfishApp::createView()', cpp)
        self.assertIn('validProfile', cpp)
        self.assertIn('m_process.setStandardErrorFile(QProcess::nullDevice())', cpp)

    def test_youtube_account_redirect_is_trusted_but_cannot_connect(self):
        cpp = read('src/youtubeweblogin.cpp')
        self.assertIn('return TubeYouTubeLogin::trustedHost(url);', cpp)
        self.assertIn('return TubeYouTubeLogin::canConnect(url);', cpp)
        self.assertIn('TubeYouTubeLogin::diagnosticDestination(url)', cpp)
        policy = read('src/youtubeloginpolicy.h')
        trusted = policy.split('inline QString trustedHost', 1)[1]
        trusted, connect = trusted.split('inline bool canConnect', 1)
        connect = connect.split('inline QString diagnosticDestination', 1)[0]
        self.assertIn('QStringLiteral("accounts.youtube.com")', trusted)
        self.assertIn('QStringLiteral("myaccount.google.com")', trusted)
        self.assertIn('if (isGoogleOAuth(url)) return QString();', trusted)
        self.assertIn('const QString host = trustedHost(url);', connect)
        self.assertNotIn('accounts.youtube.com', connect)
        self.assertNotIn('myaccount.google.com', connect)

    def test_blocked_sign_in_can_retry(self):
        qml = read('qml/auth/YouTubeLogin.qml')
        retry = qml.split('function retry() {', 1)[1].split('}', 1)[0]
        self.assertLess(retry.index('blockedMessage = ""'), retry.index('browser.load('))
        self.assertIn('onClicked: page.retry()', qml)
        self.assertIn('!page.blocked && !page.stalled', qml)
        self.assertIn('tubeLoginController.blockedPageMessage(url)', qml)

    def test_url_inbox_matches_desktop_and_registered_before_qml(self):
        source = read('src/harbour-tubefish.cpp')
        inbox = read('src/urlinbox.h')
        desktop = read('harbour-tubefish.desktop')
        self.assertIn('X-Maemo-Service=org.tubefish.TubeFish', desktop)
        self.assertIn('X-Maemo-Object-Path=/', desktop)
        self.assertIn('X-Maemo-Method=org.tubefish.TubeFish.openUrl', desktop)
        self.assertIn('Q_CLASSINFO("D-Bus Interface", "org.tubefish.TubeFish")', inbox)
        self.assertIn('Q_SCRIPTABLE void openUrl(const QStringList &urls)', inbox)
        self.assertIn('Q_SCRIPTABLE void openUrl(const QString &url)', inbox)
        self.assertIn('url.userInfo().isEmpty()', inbox)
        self.assertLess(source.index('bus.registerObject('), source.index('bus.registerService('))
        self.assertLess(source.index('bus.registerService('), source.index('SailfishApp::createView()'))
        self.assertIn('inbox.setReady()', source)
        self.assertIn('"requestExternalUrl"', source)
        self.assertNotIn('DBusAdaptor {', read('qml/harbour-tubefish.qml'))

    def test_no_added_permissions(self):
        desktop = read('harbour-tubefish.desktop')
        self.assertIn('Permissions=Internet;Audio;Downloads;Music;Videos;Secrets;WebView\n', desktop)
        self.assertNotIn('Sandboxing=Disabled', desktop)
        self.assertNotIn('x-scheme-handler/http', desktop)


if __name__ == '__main__':
    unittest.main()
