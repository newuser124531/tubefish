import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.WebView 1.0
import Sailfish.WebEngine 1.0

// Local, non-web chrome. Never collect credentials in QML or inject page JS.
ApplicationWindow {
    id: window
    initialPage: Component {
        WebViewPage {
            id: page
            property string trustedHost: tubeLoginController.trustedHost(browser.url)
            property string blockedMessage: ""
            readonly property bool blocked: blockedMessage !== ""
            property bool configured: false
            property bool stalled: false
            property bool finishing: false
            backNavigation: false
            allowedOrientations: Orientation.All
            function begin() {
                if (configured || !WebEngineSettings.initialized) return
                configured = true
                WebEngineSettings.setPreference("signon.rememberSignons", false, WebEngineSettings.BoolPref)
                WebEngineSettings.setPreference("browser.sessionstore.resume_from_crash", false, WebEngineSettings.BoolPref)
                WebEngineSettings.cookieBehavior = tubeBlockThirdParty ? WebEngineSettings.BlockThirdParty : WebEngineSettings.AcceptAll
                WebEngineSettings.setPreference("privacy.trackingprotection.enabled",tubeTrackingProtection,WebEngineSettings.BoolPref)
                WebEngineSettings.doNotTrack = tubeDoNotTrack
            }
            function retry() {
                blockedMessage = ""
                stalled = false
                browser.load("https://www.youtube.com/")
                loadDeadline.restart()
            }
            Timer { interval: 250; repeat: true; running: !page.configured; onTriggered: page.begin() }
            Timer {
                id: loadDeadline
                interval: 25000
                running: !page.blocked && (!browser.loaded || !browser.active)
                onTriggered: page.stalled = !browser.loaded || !browser.active
            }
            Component.onCompleted: begin()
            Column {
                id: chrome
                width: parent.width
                PageHeader { title: qsTr("YouTube sign-in") }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    text: page.blocked ? qsTr("Redirect stopped")
                        : page.trustedHost ? "https://" + page.trustedHost : qsTr("Opening YouTube…")
                    color: Theme.highlightColor
                    font.pixelSize: Theme.fontSizeSmall
                    elide: Text.ElideRight
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    text: page.finishing ? qsTr("Connecting…") : qsTr("After signing in, tap Connect.")
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.secondaryColor
                    visible: !page.blocked && !page.stalled
                }
                Row {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    Button { width: parent.width/2; text: qsTr("Cancel"); enabled: !page.finishing; onClicked: tubeLoginController.cancel() }
                    Button { width: parent.width/2; text: qsTr("Connect"); enabled: !page.finishing && !page.blocked && !page.stalled && browser.loaded && !browser.loading && tubeLoginController.canConnect(browser.url); onClicked: { page.finishing = true; tubeLoginController.accept(browser.url) } }
                }
                ProgressBar { width: parent.width; minimumValue: 0; maximumValue: 100; value: browser.loadProgress; visible: browser.loading }
            }
            WebView {
                id: browser
                anchors { top: chrome.bottom; bottom: parent.bottom; left: parent.left; right: parent.right }
                visible: !page.blocked
                url: "https://www.youtube.com/"
                privateMode: false
                onLoadedChanged: if (loaded && active && page.trustedHost) page.stalled = false
                onActiveChanged: if (active && loaded && page.trustedHost) page.stalled = false
                onLoadingChanged: if (loading) { page.stalled = false; loadDeadline.restart() }
                webViewPage: page
                onUrlChanged: {
                    if (page.blocked) return
                    var address = url.toString()
                    if (address.indexOf("about:neterror") === 0 || address.indexOf("about:certerror") === 0) {
                        page.stalled = true
                    } else if (address && address !== "about:blank" && !tubeLoginController.trustedHost(url)) {
                        page.blockedMessage = tubeLoginController.blockedPageMessage(url)
                        stop()
                    }
                }
            }
            Rectangle {
                anchors.fill: browser
                visible: page.stalled || page.blocked
                color: Theme.overlayBackgroundColor
                Column {
                    width: parent.width - 2 * Theme.horizontalPageMargin
                    anchors.centerIn: parent
                    spacing: Theme.paddingMedium
                    Label {
                        width: parent.width
                        text: page.blocked ? page.blockedMessage : qsTr("YouTube did not load")
                        textFormat: Text.PlainText
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                    }
                    Label {
                        width: parent.width
                        visible: !page.blocked
                        text: qsTr("Browser engine: %1 · Settings: %2 · View: %3 · Progress: %4%")
                            .arg(WebEngine.initialized ? qsTr("ready") : qsTr("not ready"))
                            .arg(WebEngineSettings.initialized ? qsTr("ready") : qsTr("not ready"))
                            .arg(browser.active ? qsTr("active") : qsTr("inactive"))
                            .arg(browser.loadProgress)
                        color: Theme.secondaryColor
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Button {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qsTr("Retry")
                        enabled: WebEngine.initialized
                        onClicked: page.retry()
                    }
                }
            }
        }
    }
}
