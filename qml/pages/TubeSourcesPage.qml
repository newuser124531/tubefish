import QtQuick 2.6
import Sailfish.Silica 1.0
TubePage {
    id: page
    property bool hideDock: true
    allowedOrientations: Orientation.All
    SilicaFlickable {
        anchors.fill: parent; contentHeight: content.height + Theme.paddingLarge
        Column {
            id: content; width: parent.width; spacing: Theme.paddingMedium
            TubeHeader { title: qsTr("Sources") }
            Label { x:Theme.horizontalPageMargin; text:qsTr("Default search provider"); color:app.textInk; font.weight:Font.Medium; font.pixelSize:Theme.fontSizeSmall * app.textScale }
            Repeater {
                model: [{key:"youtube",title:"YouTube",glyph:"youtube",desc:qsTr("Search, playback, downloads")},
                        {key:"peertube",title:"PeerTube",glyph:"peertube",desc:qsTr("Global search or custom server")},
                        {key:"dailymotion",title:"Dailymotion",glyph:"source",desc:qsTr("Public search")},
                        {key:"archive",title:"Internet Archive",glyph:"source",desc:qsTr("Public search")}]
                TubeActionRow {
                    x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:app.backend.defaultSearchSource===modelData.key ? "check" : modelData.glyph
                    title:modelData.title; subtitle:modelData.desc; enabled:app.backend.settingsLoaded && !app.backend.interfaceSaving
                    onClicked:app.backend.interfacePreference("default_search_source",modelData.key)
                }
            }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"link"; title:qsTr("Vimeo and other sites"); subtitle:qsTr("Open a public video link"); onClicked:app.openCopiedLink() }
            SectionHeader { text: qsTr("PeerTube search") }
            TextField { id: instance; width: parent.width; label: qsTr("PeerTube server"); placeholderText: "https://peertube.org"; text: app.backend.peerTubeInstance; inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoPredictiveText }
            TubeButton { width:Math.min(implicitWidth,parent.width-2*Theme.horizontalPageMargin); glyph: "check"; compact: true; anchors.horizontalCenter: parent.horizontalCenter; text: qsTr("Save server"); onClicked: {
                var value = instance.text.trim()
                if (!value.length) { app.backend.peerTubeInstance = ""; app.backend.setSetting("peertube_instance", ""); app.showToast(qsTr("Global search enabled")); return }
                app.backend.validateSource(value, function(v) {
                    if (!v.ok || !/^https:\/\/[^\/?#]+\/?$/.test(value)) { app.showToast(qsTr("Enter a valid HTTPS server")); return }
                    app.backend.peerTubeInstance = v.url; app.backend.setSetting("peertube_instance", v.url); app.showToast(qsTr("Saved"))
                })
            } }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; text: qsTr("The default server is peertube.org. Clear the server and save to use SepiaSearch."); color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall * app.textScale; wrapMode: Text.Wrap }
        }
        VerticalScrollDecorator {}
    }
}
