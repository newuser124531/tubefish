import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0
TubePage {
    id: page
    property bool hideDock: true
    allowedOrientations: Orientation.All
    property bool advancedSession: false
    property string provider: ""
    SilicaFlickable {
        anchors.fill: parent; contentHeight: content.height + Theme.paddingLarge
        Column {
            id: content; width: parent.width; spacing: Theme.paddingMedium
            TubeHeader { title: page.provider === "youtube" ? "YouTube" : page.provider === "peertube" ? "PeerTube" : qsTr("Accounts") }
            Column {
                width:parent.width; spacing:Theme.paddingSmall; visible:!page.provider.length
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"youtube"; title:"YouTube"; subtitle:app.backend.privateSession ? qsTr("Private viewing") : app.backend.savedSessionBlocked ? qsTr("Saved session removal pending") : app.backend.youtubeLoggedIn ? ((app.backend.ytSelectedName || qsTr("Connected")) + " · " + (app.backend.rememberedSession ? qsTr("Saved") : qsTr("Session only"))) : app.backend.rememberedSession ? qsTr("Saved session") : qsTr("Signed out"); onClicked:pageStack.push(Qt.resolvedUrl("TubeAccountsPage.qml"),{provider:"youtube"}) }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"peertube"; title:"PeerTube"; subtitle:app.backend.peerAccountOrigin || qsTr("Signed out"); onClicked:pageStack.push(Qt.resolvedUrl("TubeAccountsPage.qml"),{provider:"peertube"}) }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Public access"); color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall * app.textScale }
                Repeater { model:["Dailymotion","Vimeo","Internet Archive"]; TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"source"; title:modelData; subtitle:qsTr("No account integration"); enabled:false } }
            }

            Column {
                x: Theme.horizontalPageMargin; width: parent.width-2*x; spacing: Theme.paddingSmall; visible:page.provider === "youtube"
                Label { width: parent.width; text: app.backend.privateSession ? qsTr("Private viewing") : app.backend.youtubeLoggedIn ? (app.backend.ytSelectedName || qsTr("Session active")) : app.backend.rememberedSession && !app.backend.savedSessionBlocked ? qsTr("Saved session") : qsTr("Signed out"); color: app.textInk; font.weight:Font.DemiBold; wrapMode: Text.Wrap }
                TubeButton { width: parent.width; glyph: "privacy"; emphasized: true; visible: app.backend.privateSession; enabled: !app.backend.accountBusy && !app.vaultBusy; text: qsTr("End private session"); onClicked: app.backend.setPrivateSession(false) }
                TubeActionRow { width: parent.width; glyph: "secure-session"; title: qsTr("Unlock saved session"); visible: app.backend.rememberedSession && !app.backend.savedSessionBlocked && !app.backend.privateSession && !app.backend.youtubeLoggedIn; enabled: !app.backend.accountBusy && !app.vaultBusy; onClicked: app.unlockAccount() }
                TubeButton { width: parent.width; glyph: "account"; emphasized: true; text: qsTr("Sign in to YouTube"); visible: !app.backend.privateSession && !app.backend.youtubeSessionPresent && !app.backend.rememberedSession; enabled: app.backend.pyReady && app.backend.settingsLoaded && !app.backend.accountBusy && !app.vaultBusy; onClicked: pageStack.push(connectDialog) }
                TubeButton { width: parent.width; glyph: "close"; text: qsTr("Cancel sign-in"); visible: app.youtubeWebLogin.browserOpen; onClicked: app.youtubeWebLogin.cancel() }
                Label { width: parent.width; text: app.vaultMessage; visible: text.length > 0; wrapMode: Text.Wrap; color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall * app.textScale }
                Label { width: parent.width; text: app.youtubeLoginMessage; visible: text.length > 0; wrapMode: Text.Wrap; color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall * app.textScale }
                TubeToggle { width: parent.width; text: qsTr("Use account for search and playback"); visible: app.backend.youtubeLoggedIn && !app.backend.privateSession; enabled: !app.backend.accountBusy && !app.vaultBusy; checked: app.backend.youtubeAccountMedia; onClicked: app.backend.allowYoutubeAccountMedia(!checked) }
                TubeActionRow { width: parent.width; glyph: "settings"; title: qsTr("Advanced session options"); visible: !app.backend.privateSession && !app.backend.youtubeSessionPresent && !app.backend.rememberedSession; enabled: !app.backend.accountBusy && !app.vaultBusy; onClicked: page.advancedSession = !page.advancedSession }
                TubeActionRow { width: parent.width; glyph: "import"; title: qsTr("Import session file"); visible: page.advancedSession && !app.backend.privateSession && !app.backend.youtubeLoggedIn && !app.backend.rememberedSession; enabled: !app.backend.accountBusy && !app.vaultBusy; onClicked: pageStack.push(picker) }
                Label { width:parent.width; text:app.backend.rememberedSession ? qsTr("Session saved") : qsTr("Session only"); color:app.textMuted; visible:app.backend.youtubeLoggedIn; font.pixelSize:Theme.fontSizeExtraSmall * app.textScale }
                TubeActionRow { width: parent.width; glyph: "secure-session"; title: app.backend.rememberedSession ? qsTr("Update saved session") : qsTr("Remember securely"); subtitle: app.backend.rememberedSession ? qsTr("Saved on this device") : ""; visible: app.backend.youtubeLoggedIn; enabled: !app.backend.accountBusy && !app.vaultBusy; onClicked: app.rememberAccount() }
                TubeActionRow { width: parent.width; glyph: "account"; title: qsTr("Switch YouTube identity"); visible: app.backend.youtubeLoggedIn; enabled: !app.vaultBusy; onClicked: pageStack.push(Qt.resolvedUrl("YtAccountsPage.qml")) }
                TubeActionRow { width: parent.width; glyph: "import"; title: qsTr("Import follows and playlists"); visible: app.backend.youtubeLoggedIn; enabled: !app.vaultBusy; onClicked: app.importYoutubeAccount() }
                TubeButton { width: parent.width; glyph: "close"; visible: app.backend.youtubeSessionPresent || app.backend.rememberedSession || app.vaultNeedsCleanup; enabled: !app.backend.accountBusy && !app.vaultBusy; text: qsTr("Sign out"); onClicked: app.forgetAccount() }

                BusyIndicator { anchors.horizontalCenter: parent.horizontalCenter; running: app.backend.accountBusy || app.vaultBusy; visible: running; size: BusyIndicatorSize.Small }

            }
            Column {
                x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall; visible:page.provider === "peertube"
                Label { width:parent.width; text:app.backend.peerAccountOrigin || qsTr("Signed out"); color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeSmall * app.textScale; elide:Text.ElideRight }
                TubeActionRow { width:parent.width; glyph:"account"; title:qsTr("Sign in"); visible:!app.backend.peerAccountOrigin; enabled:app.backend.peerAccountReady && !app.backend.privateSession && !app.backend.peerAccountBusy; onClicked:pageStack.push(Qt.resolvedUrl("TubePeerLoginPage.qml")) }
                TubeActionRow { width:parent.width; glyph:"import"; title:qsTr("Import follows"); visible:!!app.backend.peerAccountOrigin; enabled:!app.backend.peerAccountBusy && !app.backend.privateSession; onClicked:app.backend.peerImport() }
                TubeActionRow { width:parent.width; glyph:"close"; title:qsTr("Sign out"); visible:!!app.backend.peerAccountOrigin; enabled:!app.backend.peerAccountBusy; onClicked:{app.backend.peerLogout();app.showToast(qsTr("Signed out"))} }
            }


        }
        VerticalScrollDecorator {}
    }
    Component {
        id: connectDialog
        Dialog {
            id: confirmation
            canAccept: !app.backend.accountBusy && !app.backend.privateSession && !app.vaultBusy
            onAccepted: app.startYoutubeWebLogin(remember.checked)
            Column {
                width: parent.width
                spacing: Theme.paddingMedium
                DialogHeader { title: qsTr("Connect YouTube"); acceptText: qsTr("Continue") }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Sign in, then tap Connect. Experimental login."); wrapMode:Text.Wrap; color:Theme.secondaryColor }
                TubeToggle { id: remember; width:parent.width; text:qsTr("Stay signed in"); checked:true; onClicked:checked=!checked }
            }
        }
    }
    Component {
        id: picker
        FilePickerPage {
            title: qsTr("Select session file")
            nameFilters: ["*.txt", "*.cookies"]
            onSelectedContentPropertiesChanged: {
                var path = selectedContentProperties.filePath
                if (!path) return
                var win = app
                win.backend.importSessionFile(path, function(res){
                    win.showToast(res && res.ok ? qsTr("Signed in") : (res && res.error || qsTr("Import failed")))
                })
            }
        }
    }
}
