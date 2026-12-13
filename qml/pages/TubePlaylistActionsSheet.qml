import QtQuick 2.0
import Sailfish.Silica 1.0
TubeSheet {
    id: sheet
    property var record: ({})
    readonly property bool saved: app.backend.playlists.some(function(p){return p.yt_id === sheet.record.id})
    title: record.title || qsTr("Playlist actions")
    onDismissed: app.closeSheet()
    TubeActionRow {
        x: Theme.horizontalPageMargin; width: parent.width - 2*x
        glyph: "playlists"; title: qsTr("View playlist"); flat: true
        onClicked: {
            var id = sheet.record.id, name = sheet.record.title
            app.closeSheet()
            pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"), {ytRef:id,playlistTitle:name})
        }
    }
    Repeater {
        model: [{key:"save",glyph:"watch-later",title:sheet.saved ? qsTr("Saved to Library") : qsTr("Save playlist")},
                {key:"download",glyph:"download",title:qsTr("Download videos")},
                {key:"playlist",glyph:"add-playlist",title:qsTr("Add videos to playlist")}]
        TubeActionRow {
            x: Theme.horizontalPageMargin; width: parent.width - 2*x
            active: modelData.key === "save" && sheet.saved
            glyph: modelData.glyph; title: modelData.title; flat: true
            enabled: !app.backend.privateSession && !(modelData.key === "save" && sheet.saved)
            onClicked: {
                var id = sheet.record.id, action = modelData.key
                app.closeSheet()
                app.playlistQuickAction(id, action)
            }
        }
    }
}
