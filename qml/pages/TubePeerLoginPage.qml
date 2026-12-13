import QtQuick 2.0
import Sailfish.Silica 1.0

TubePage {
    id: page
    property bool hideDock: true
    property string errorText: ""
    allowedOrientations: Orientation.Portrait
    SilicaFlickable {
        anchors.fill:parent; contentHeight:body.height+Theme.paddingLarge
        Column {
            id:body
            width:parent.width; spacing:Theme.paddingMedium
            TubeHeader { title:qsTr("PeerTube sign-in") }
            Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Sign in to your PeerTube server."); wrapMode:Text.Wrap; color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeSmall * app.textScale }
            TextField { id:server; width:parent.width; label:qsTr("Server"); placeholderText:"https://video.example.org"; text:app.backend.peerTubeInstance; inputMethodHints:Qt.ImhUrlCharactersOnly | Qt.ImhNoPredictiveText; enabled:!app.backend.peerAccountBusy }
            TextField { id:user; width:parent.width; label:qsTr("Username"); placeholderText:qsTr("Username"); inputMethodHints:Qt.ImhNoPredictiveText; enabled:!app.backend.peerAccountBusy }
            TextField { id:pass; width:parent.width; label:qsTr("Password"); placeholderText:qsTr("Password"); echoMode:TextInput.Password; inputMethodHints:Qt.ImhSensitiveData | Qt.ImhNoPredictiveText; enabled:!app.backend.peerAccountBusy }
            Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Credentials go only to this server. Session ends when TubeFish closes."); wrapMode:Text.Wrap; color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeExtraSmall * app.textScale }
            Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:text.length>0; text:page.errorText; wrapMode:Text.Wrap; color:Theme.highlightColor; font.pixelSize:Theme.fontSizeSmall * app.textScale }
            TubeButton {
                width:Math.min(implicitWidth,parent.width-2*Theme.horizontalPageMargin)
                anchors.horizontalCenter:parent.horizontalCenter; glyph:"account"; emphasized:true; text:qsTr("Sign in")
                enabled:!app.backend.privateSession && !app.backend.peerAccountBusy && app.backend.peerAccountReady && server.text.length>0 && user.text.length>0 && pass.text.length>0
                onClicked:{
                    page.errorText=""
                    app.backend.peerLogin(server.text.trim(),user.text,pass.text,function(res){
                        if (!page) return
                        if (res.ok) { app.showToast(qsTr("Signed in")); if (pageStack.currentPage===page) pageStack.pop() }
                        else page.errorText=res.error || qsTr("Sign-in failed")
                    })
                    pass.text=""
                    Qt.inputMethod.hide()
                }
            }
            BusyIndicator { anchors.horizontalCenter:parent.horizontalCenter; running:app.backend.peerAccountBusy; visible:running; size:BusyIndicatorSize.Small }
        }
        VerticalScrollDecorator {}
    }
}
