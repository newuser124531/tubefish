// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/SettingsPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
TubePage {
    id:page
    property bool hideDock:true
    allowedOrientations:Orientation.All
    SilicaFlickable {
        anchors.fill:parent; contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content; width:parent.width; spacing:Theme.paddingSmall
            TubeHeader { title:qsTr("Settings") }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"account"; title:qsTr("Accounts"); subtitle:app.backend.youtubeLoggedIn ? app.backend.ytSelectedName || qsTr("Connected") : qsTr("Manage profiles"); onClicked:pageStack.push(Qt.resolvedUrl("TubeAccountsPage.qml")) }
            SectionHeader { text:qsTr("Experience") }
            Repeater {
                model:[{name:qsTr("Appearance"),glyph:"palette",sub:qsTr("Sailfish ambience"),key:"appearance"},{name:qsTr("Playback"),glyph:"play",sub:qsTr("Quality, fullscreen and audio"),key:"playback"},{name:qsTr("Downloads"),glyph:"download",sub:qsTr("Storage and folder"),key:"downloads"}]
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:modelData.glyph; title:modelData.name; subtitle:modelData.sub; onClicked:pageStack.push(Qt.resolvedUrl("TubeSettingsDetailPage.qml"),{section:modelData.key}) }
            }
            SectionHeader { text:qsTr("Services and privacy") }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"channels"; title:qsTr("Sources"); subtitle:qsTr("Providers and discovery"); onClicked:pageStack.push(Qt.resolvedUrl("TubeSourcesPage.qml")) }
            Repeater {
                model:[{name:qsTr("Privacy"),glyph:"shield",sub:qsTr("Private viewing, history and web protection"),key:"privacy"},{name:qsTr("Link handling"),glyph:"link",sub:qsTr("External video links"),key:"links"},{name:qsTr("About and tools"),glyph:"info",sub:qsTr("Version and playback tools"),key:"about"}]
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:modelData.glyph; title:modelData.name; subtitle:modelData.sub; onClicked:pageStack.push(Qt.resolvedUrl("TubeSettingsDetailPage.qml"),{section:modelData.key}) }
            }
        }
        VerticalScrollDecorator {}
    }
}
