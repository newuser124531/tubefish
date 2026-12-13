import QtQuick 2.0
import Sailfish.Silica 1.0
TubePage {
    id: page
    readonly property bool tubeRoot: true
    readonly property string tubeSection: "library"
    allowedOrientations: Orientation.All
    function watchLaterArt() {
        for (var i=0; i<app.backend.playlists.length; i++)
            if (app.backend.playlists[i].role === "watch_later") return app.backend.playlists[i].thumbnail || ""
        return ""
    }
    SilicaFlickable {
        anchors { fill: parent; bottomMargin: app.browseBottom }
        contentHeight: content.height + Theme.paddingLarge
        Column {
            id: content
            width: parent.width
            spacing: Theme.paddingSmall
            TubeHeader { title: qsTr("Library"); rootPage: true; settings: true }
            Grid {
                id: collections
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                columns: width >= 2*Math.max(downloadsCard ? downloadsCard.minimumWidth : 0,savedCard ? savedCard.minimumWidth : 0)+spacing ? 2 : 1
                spacing: Theme.paddingMedium
                TubeCollectionCard {
                    id:downloadsCard
                    width: (collections.width - (collections.columns-1)*collections.spacing) / collections.columns
                    title: qsTr("Downloads"); glyph: "download"
                    subtitle: qsTr("%1 offline items").arg(app.backend.downloads.length)
                    onClicked: pageStack.push(Qt.resolvedUrl("DownloadsPage.qml"))
                }
                TubeCollectionCard {
                    id:savedCard
                    width: (collections.width - (collections.columns-1)*collections.spacing) / collections.columns
                    title: qsTr("Watch later"); glyph: "watch-later"; artwork: page.watchLaterArt()
                    subtitle: qsTr("%1 saved videos").arg(app.backend.watchLaterIds.length)
                    onClicked: app.openWatchLater()
                }
            }
            TubeActionRow {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                glyph: "following"; title: qsTr("Following"); flat: true
                subtitle: qsTr("%1 channels").arg(app.backend.subscriptions.length + app.backend.sourceFollows.length)
                onClicked: app.navigateTo("subscriptions")
            }
            TubeActionRow {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                glyph: "playlists"; title: qsTr("Playlists"); flat: true
                subtitle: qsTr("%1 collections").arg(app.backend.playlists.length)
                onClicked: pageStack.push(Qt.resolvedUrl("PlaylistsPage.qml"))
            }
            TubeActionRow {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                glyph: "history"; title: qsTr("History"); flat: true
                subtitle: qsTr("Recently watched")
                onClicked: pageStack.push(Qt.resolvedUrl("HistoryPage.qml"))
            }
            Item {
                width: parent.width; height: Theme.paddingLarge
                Rectangle { anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: Theme.horizontalPageMargin }
                    height: Math.max(1, Theme.pixelRatio); color: app.editorial ? app.uiLine : Theme.rgba(Theme.primaryColor, 0.12) }
            }
            TubeActionRow {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                glyph: "queue"; title: qsTr("Playback queue"); flat: true
                subtitle: qsTr("%1 videos").arg(app.playQueue.length)
                onClicked: pageStack.push(Qt.resolvedUrl("TubePlayQueuePage.qml"))
            }
            TubeActionRow {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                glyph: "download-queue"; title: qsTr("Download queue"); flat: true
                subtitle: qsTr("%1 transfers").arg(app.backend.downloadQueue.length)
                onClicked: pageStack.push(Qt.resolvedUrl("TubeDownloadQueuePage.qml"))
            }
        }
        VerticalScrollDecorator {}
    }
}
