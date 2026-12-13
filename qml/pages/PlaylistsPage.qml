// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/PlaylistsPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// The playlist library: user-made local lists and saved YouTube playlists.
TubePage {
    id: page

    readonly property var visibleRows:Logic.collectionRows(app.backend.playlists,app.backend.collectionView("playlists"),"playlists")
    TubeSelection {
        id: bulkSelection
        mode: "playlists"
        available: page.visibleRows.length
        getRows: function(){return page.visibleRows}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onCollectionViewsChanged:bulkSelection.reconcile(); onPrivateCollectionViewsChanged:bulkSelection.reconcile() }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "library"
    allowedOrientations: Orientation.All

    Component.onCompleted: app.backend.loadPlaylists()

    function fmtCount(n) { return qsTr("%n video(s)", "", n || 0) }

    SilicaListView {
        id: listView
        anchors { fill: parent; bottomMargin: app.browseBottom + selectionBar.height }
        model: page.visibleRows

        PullDownMenu {
            MenuItem {
                text: qsTr("Add YouTube playlist")
                onClicked: pageStack.push(ytDialog)
            }
            MenuItem {
                text: qsTr("New playlist")
                onClicked: pageStack.push(newDialog)
            }
        }

        header: Column {
            width:listView.width; spacing:Theme.paddingSmall
            TubeHeader { selection:bulkSelection; title:qsTr("Playlists"); filterAvailable:true; onFilterClicked:app.collectionFilter("playlists") }
            Row { x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall
                TubeButton { width:(parent.width-parent.spacing)/2; glyph:"plus"; text:qsTr("New playlist"); onClicked:pageStack.push(newDialog) }
                TubeButton { width:(parent.width-parent.spacing)/2; glyph:"link"; text:qsTr("Add playlist"); onClicked:pageStack.push(ytDialog) }
            }
        }

        delegate: ListItem {
            id: item
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(modelData)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(modelData); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width: listView.width
            contentHeight: Theme.itemSizeLarge

            menu: ContextMenu {
                MenuItem {
                    visible: modelData.kind === "youtube"
                    text: qsTr("Refresh from YouTube")
                    onClicked: app.backend.refreshPlaylist(modelData.id, function(pl) {
                        if (!pl) app.showToast(qsTr("Couldn't refresh playlist"))
                    })
                }
                MenuItem {
                    text: qsTr("Delete")
                    onClicked: {
                        var pid = modelData.id, t = modelData.title
                        Remorse.popupAction(page, qsTr("Deleting %1").arg(t),
                            function() { app.backend.deletePlaylist(pid) })
                    }
                }
            }

            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor,bulkSelection.contains(modelData) ? 0.17 : 0); visible:bulkSelection.active }
            TubeIconAction { id: overflow; visible:!bulkSelection.active; width:visible ? Theme.itemSizeSmall : 0; anchors { right:parent.right; rightMargin:Theme.paddingSmall; verticalCenter:parent.verticalCenter } glyph:bulkSelection.active ? (bulkSelection.contains(modelData) ? "check" : "plus") : "more"; label:qsTr("Select playlist"); showLabel:false; enabled:!app.backend.privateSession; onClicked:{item.openMenu()} }
            Rectangle {
                id: cover
                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin+item.selectionInset
                          verticalCenter: parent.verticalCenter }
                height: Theme.itemSizeLarge - Theme.paddingMedium
                width: Math.round(height * 16 / 9)
                radius: Theme.paddingSmall / 2
                color: Theme.rgba(Theme.secondaryColor, 0.2)
                clip: true
                Image {
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(parent.width, parent.height)   // #9: decode to the display box, not full res
                    source: modelData.thumbnail || ""
                }
                // little YT badge for saved YouTube playlists
                Rectangle {
                    visible: modelData.kind === "youtube"
                    anchors { right: parent.right; bottom: parent.bottom; margins: 2 }
                    radius: 2
                    color: "#C8CC0000"
                    width: ytLabel.width + Theme.paddingSmall
                    height: ytLabel.height + 2
                    Label { id: ytLabel; anchors.centerIn: parent; text: "YT"
                            color: "white"; font.pixelSize: Theme.fontSizeTiny * app.textScale }
                }
            }
            Column {
                anchors { left: cover.right; leftMargin: Theme.paddingMedium
                          right: overflow.left; rightMargin: Theme.paddingSmall
                          verticalCenter: parent.verticalCenter }
                Label {
                    width: parent.width
                    text: modelData.title
                    truncationMode: TruncationMode.Fade
                    color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
                }
                Label {
                    width: parent.width
                    text: page.fmtCount(modelData.count)
                    font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
                    color: Theme.secondaryColor
                }
            }

            onClicked:{if(bulkSelection.active)bulkSelection.toggle(modelData);else pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"),{playlistId:modelData.id,playlistTitle:modelData.title})}
        }

        ViewPlaceholder {
            enabled: page.visibleRows.length === 0
            text: app.backend.playlists.length ? qsTr("No matches") : qsTr("No playlists")
            hintText: ""
        }
        VerticalScrollDecorator { }
    }

    // --- New (local) playlist dialog ---
    Component {
        id: newDialog
        Dialog {
            id: dlg
            canAccept: nameField.text.trim().length > 0
            Column {
                width: parent.width
                DialogHeader { title: qsTr("New playlist") }
                TextField {
                    id: nameField
                    width: parent.width
                    label: qsTr("Name")
                    placeholderText: qsTr("Playlist name")
                    EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                    EnterKey.onClicked: if (dlg.canAccept) dlg.accept()
                }
            }
            onAccepted: app.backend.createPlaylist(nameField.text.trim())
        }
    }

    // --- Add YouTube playlist dialog ---
    Component {
        id: ytDialog
        Dialog {
            id: yd
            canAccept: urlField.text.trim().length > 0
            Column {
                width: parent.width
                DialogHeader { title: qsTr("Add YouTube playlist") }
                TextField {
                    id: urlField
                    width: parent.width
                    label: qsTr("Playlist URL or ID")
                    placeholderText: "youtube.com/playlist?list=…"
                    EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                    EnterKey.onClicked: if (yd.canAccept) yd.accept()
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2 * Theme.horizontalPageMargin
                    wrapMode: Text.Wrap
                    text: qsTr("Fetches the playlist's videos and saves it to your library.")
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
                }
            }
            onAccepted: app.backend.saveYoutubePlaylist(urlField.text.trim(), function(res) {
                if (!res || !res.ok)
                    app.showToast((res && res.error) ? res.error : qsTr("Couldn't save playlist"))
            })
        }
    }
}
