// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/PlaylistPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// One playlist's videos. Tap a video to play it. (Part 2 will make it auto-continue down the
// list from the tapped point.)
TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: !page.ytView && page.playlistKind === "local" ? "playlist" : "videos"
        available: itemsModel.count
        getRows: function(){return Logic.modelRows(itemsModel,function(r){return page.recordFor(r,false)})}
        playlistId: !page.ytView && page.playlistKind === "local" ? page.playlistId : ""
        refresh: function(){page.load()}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "library"
    allowedOrientations: Orientation.All

    property string playlistId: ""
    property string playlistTitle: ""
    property string playlistKind: "local"
    property string ytRef: ""          // set → view an unsaved YouTube playlist by list id/URL
    property bool ytView: ytRef.length > 0
    property bool saved: false
    property bool loading: true
    property bool _autoRefreshed: false   // auto-fetch an imported YT playlist's videos once, on open

    ListModel { id: itemsModel; dynamicRoles: true }

    function fmtDur(sec) { return Logic.fmtDur(sec) }

    function load() {
        page.loading = true
        if (page.ytView) {
            app.backend.youtubePlaylist(page.ytRef, function(res) {
                page.loading = false
                itemsModel.clear()
                if (!res || !res.ok) {
                    app.showToast((res && res.error) ? res.error : qsTr("Couldn't load playlist"))
                    return
                }
                page.playlistTitle = res.title || page.playlistTitle
                page.playlistKind = "youtube"
                var yits = res.items || []
                for (var j = 0; j < yits.length; j++) itemsModel.append(yits[j])
            })
            return
        }
        app.backend.getPlaylist(page.playlistId, function(pl) {
            itemsModel.clear()
            if (!pl) { page.loading = false; return }
            page.playlistTitle = pl.title || page.playlistTitle
            page.playlistKind = pl.kind || "local"
            var its = pl.items || []
            // First open of a freshly-imported YouTube playlist (no items stored yet) → pull its
            // videos now instead of making the user tap "Refresh from YouTube". Fires once
            // (_autoRefreshed), so a genuinely empty or fetch-failed playlist can't loop. The
            // spinner stays up: refreshPlaylist re-fetches, then its callback re-runs load().
            if (Logic.shouldAutoRefreshPlaylist(page.playlistKind, its.length, page._autoRefreshed)) {
                page._autoRefreshed = true
                app.backend.refreshPlaylist(page.playlistId, function() { page.load() })
                return
            }
            for (var i = 0; i < its.length; i++) itemsModel.append(its[i])
            page.loading = false
        })
    }
    Component.onCompleted: load()

    function recordFor(it, returnToList) {
        var v = Logic.videoRecord(it.id,it.title,it.uploader,it.duration,it.thumbnail,
                                  it.id.indexOf("://") < 0 ? "youtube" : "",it.channel_id || "", "")
        v.playlistRef = page.ytView ? page.ytRef : ""
        v.localPlaylist = page.ytView ? "" : page.playlistId
        v.playlistTitle = page.playlistTitle
        v.returnToPlaylist = !!returnToList
        v.canRemoveFromPlaylist = !!returnToList && page.playlistKind === "local"
        return v
    }

    // Play the tapped video and seed the autoplay queue so it continues down the list from here.
    function playAt(index) {
        if (index < 0 || index >= itemsModel.count) return
        var arr = []
        for (var i = 0; i < itemsModel.count; i++) {
            var it = itemsModel.get(i)
            arr.push(Logic.videoRecord(it.id,it.title,it.uploader,it.duration,it.thumbnail, it.id.indexOf("://") < 0 ? "youtube" : "",it.channel_id || "",""))
        }
        var queued = app.updateQueue(arr, index) && app.isQueued(arr[index].id)
        app.playItem(page.recordFor(itemsModel.get(index), false), queued, false)
    }

    function shufflePlaylist() {
        if(app.backend.privateSession || !itemsModel.count)return
        var rows=Logic.modelRows(itemsModel,function(r){return page.recordFor(r,false)})
        for(var i=rows.length-1;i>0;i--){var j=Math.floor(Math.random()*(i+1)), v=rows[i]; rows[i]=rows[j];rows[j]=v}
        if(app.updateQueue(rows,0) && app.isQueued(rows[0].id))app.playItem(rows[0],true,false)
    }
    SilicaListView {
        id: listView
        anchors { fill: parent; bottomMargin: app.browseBottom + selectionBar.height }
        model: itemsModel

        PullDownMenu {
            MenuItem {
                visible: page.ytView
                text: page.saved ? qsTr("Saved to library ✓") : qsTr("Save to library")
                enabled: !page.saved
                onClicked: {
                    page.saved = true
                    app.backend.saveYoutubePlaylist(page.ytRef, function(res) {
                        if (res && res.ok) return
                        if (page) page.saved = false     // let the user retry
                        app.showToast((res && res.error) ? res.error : qsTr("Couldn't save playlist"))
                    })
                }
            }
            MenuItem {
                visible: page.playlistKind === "youtube" && !page.ytView
                text: qsTr("Refresh from YouTube")
                onClicked: app.backend.refreshPlaylist(page.playlistId, function(pl) {
                    if (!pl) app.showToast(qsTr("Couldn't refresh playlist"))
                    if (page) page.load()
                })
            }
            MenuItem {
                text: qsTr("Play all")
                enabled: itemsModel.count > 0
                onClicked: page.playAt(0)
            }
        }

        header: Column {
            width:listView.width; spacing:Theme.paddingSmall
            TubeHeader { selection:bulkSelection; title:page.playlistTitle }
            Row {
                x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingMedium; visible:!bulkSelection.active
                Rectangle { width:parent.width*0.36; height:width*9/16; radius:Theme.paddingMedium; color:Theme.rgba(Theme.primaryColor,0.09); clip:true
                    Image { anchors.fill:parent; source:itemsModel.count>0 ? itemsModel.get(0).thumbnail || "" : ""; fillMode:Image.PreserveAspectCrop; asynchronous:true }
                }
                TubeVideoMetadata { width:parent.width*0.55; headline:page.playlistTitle; byline:qsTr("%1 videos").arg(itemsModel.count); details:page.playlistKind==="youtube" ? qsTr("YouTube") : qsTr("Local playlist") }
            }
            TubeButtonGroup {
                x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:!bulkSelection.active
                TubeButton { glyph:"play"; text:qsTr("Play all"); emphasized:true; enabled:itemsModel.count>0; onClicked:page.playAt(0) }
                TubeButton { glyph:"shuffle"; text:qsTr("Shuffle"); enabled:itemsModel.count>0 && !app.backend.privateSession; onClicked:page.shufflePlaylist() }
            }
        }

        delegate: ListItem {
            id: item
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(item.record)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(item.record); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width: listView.width
            readonly property var metrics: Logic.mediaRowMetrics(width,Theme.horizontalPageMargin,Theme.paddingMedium,app.iconActionSize,selectionInset,app.textScale,app.densityScale)
            property real thumbW: metrics.thumbnail
            property real thumbH: Math.round(thumbW * 9 / 16)
            contentHeight: Math.max(thumbH, videoMetadata.height, overflow.height) + 2 * Theme.paddingSmall

            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor, bulkSelection.contains(item.record) ? 0.17 : 0); visible:bulkSelection.active }
            property var record: {
                var v = page.recordFor(model, true)
                v.refreshPlaylist = function() { if (page) page.load() }
                return v
            }
            TubeIconAction {
                id: overflow; visible:!bulkSelection.active; width:visible ? app.iconActionSize : 0; z: 2
                anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                glyph: bulkSelection.active ? "selection" : "more"; label: bulkSelection.active ? qsTr("Toggle selection") : qsTr("Video actions"); showLabel: false
                onClicked: { if (bulkSelection.active) bulkSelection.toggle(item.record); else app.videoActions(item.record) }
            }

            Rectangle {
                id: vThumb
                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin+item.selectionInset
                          verticalCenter: parent.verticalCenter }
                width: item.thumbW; height: item.thumbH
                radius: Theme.paddingSmall / 2
                color: Theme.rgba(Theme.secondaryColor, 0.2)
                clip: true
                Image {
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(parent.width, parent.height)   // #9: decode to the display box, not full res
                    source: model.thumbnail || ""
                }
                WatchOverlay { anchors.fill: parent; videoId: model.id || ""; live: !!model.live }
                Rectangle {
                    visible: model.duration > 0
                    anchors { right: parent.right; bottom: parent.bottom; margins: Theme.paddingSmall / 2 }
                    radius: 3
                    color: "#C8000000"
                    width: durLabel.width + Theme.paddingSmall
                    height: durLabel.height + Theme.paddingSmall / 2
                    Label { id: durLabel; anchors.centerIn: parent; text: page.fmtDur(model.duration)
                            color: "white"; font.pixelSize: Theme.fontSizeExtraSmall * app.textScale }
                }
            }
            TubeVideoMetadata {
                id: videoMetadata
                x: vThumb.x + vThumb.width + Theme.paddingMedium
                width: Math.max(1,parent.width-x-overflow.width-Theme.horizontalPageMargin-Theme.paddingSmall)
                anchors.verticalCenter: parent.verticalCenter
                headline: model.title; byline: model.uploader || ""; emphasized: item.highlighted
            }

            onClicked: { if (bulkSelection.active) bulkSelection.toggle(item.record); else page.playAt(index) }
        }

        ViewPlaceholder {
            enabled: !page.loading && itemsModel.count === 0
            text: qsTr("Empty playlist")
            hintText: page.playlistKind === "local"
                      ? qsTr("Use Save on a video to add it here") : ""
        }
        VerticalScrollDecorator { }
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.loading
    }
}
