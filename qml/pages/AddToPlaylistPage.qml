// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/AddToPlaylistPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0

// Picker shown by "Add to playlist" (long-press). Lists local playlists to add the video to,
// with a shortcut to make a new one. (Saved YouTube playlists are mirrors of YouTube, so we
// don't add to those.)
TubePage {
    id: page
    allowedOrientations: Orientation.All

    property var videos: []
    property var savedCallback: null
    property var video: null    // {id, title, uploader, duration, thumbnail}

    // Only local playlists can be added to; re-derives when the library changes.
    property var localPlaylists: {
        var out = []
        var pl = app.backend.playlists
        for (var i = 0; i < pl.length; i++)
            if (pl[i].kind === "local") out.push(pl[i])
        return out
    }

    Component.onCompleted: app.backend.loadPlaylists()

    function addItems(plId) {
        var items = page.videos.length ? page.videos : [page.video]
        var valid = items.filter(function(item){return item && item.id})
        var notify=page.savedCallback
        if (valid.length) app.backend.bulkLibrary("add_playlist",valid,plId,function(result){if(result.ok && typeof notify === "function")notify()})
    }
    function addTo(plId) {
        page.addItems(plId)
        pageStack.pop()
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: page.localPlaylists

        header: Column {
            width: listView.width
            TubeHeader { title: qsTr("Add to playlist") }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                visible: text.length > 0
                text: page.videos.length ? qsTr("%1 videos selected").arg(page.videos.length) : page.video ? (page.video.title || "") : ""
                truncationMode: TruncationMode.Fade
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall * app.textScale
            }
            Item { width: 1; height: Theme.paddingMedium }
            BackgroundItem {
                id: newItem
                width: parent.width
                height: Theme.itemSizeMedium
                TubeNavIcon {
                    id: plusIcon
                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                              verticalCenter: parent.verticalCenter }
                    kind: "add"
                    highlighted: newItem.highlighted
                    width: Theme.iconSizeMedium; height: width
                }
                Label {
                    anchors { left: plusIcon.right; leftMargin: Theme.paddingMedium
                              verticalCenter: parent.verticalCenter }
                    text: qsTr("New playlist…")
                    color: newItem.highlighted ? Theme.highlightColor : Theme.primaryColor
                }
                onClicked: pageStack.push(newDialog)
            }
        }

        delegate: ListItem {
            id: item
            width: listView.width
            contentHeight: Theme.itemSizeMedium
            Label {
                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                          right: countLabel.left; rightMargin: Theme.paddingMedium
                          verticalCenter: parent.verticalCenter }
                text: modelData.title
                truncationMode: TruncationMode.Fade
                color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            Label {
                id: countLabel
                anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin
                          verticalCenter: parent.verticalCenter }
                text: "" + (modelData.count || 0)
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            }
            onClicked: page.addTo(modelData.id)
        }

        ViewPlaceholder {
            enabled: page.localPlaylists.length === 0
            text: qsTr("No local playlists")
            hintText: qsTr("Tap New playlist… above to make one")
        }
        VerticalScrollDecorator { }
    }

    // Make a new playlist and drop the video straight into it.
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
            onAccepted: app.backend.createPlaylist(nameField.text.trim(), function(res) {
                if (res && res.id) {
                    page.addItems(res.id)
                    pageStack.pop(page)
                }
            })
        }
    }
}
