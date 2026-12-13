// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/ChannelPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// A channel profile: header + recent uploads. `channelRef` may be a channel_id or any
// channel URL — the Python side normalises it. Reached from a video's channel name and
// from the subscriptions list.
TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "videos"
        available: videosModel.count
        getRows: function(){return Logic.modelRows(videosModel,function(r){return Logic.videoRecord(r.id,r.title,r.uploader || page.channelName,r.duration,r.thumbnail,"youtube",page.channelId || r.channel_id || "", "")})}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "subscriptions"
    allowedOrientations: Orientation.All

    property string channelRef: ""
    property string channelName: ""
    property string channelId: ""
    property string channelUrl: ""
    property string channelThumb: ""
    property int channelSubs: 0
    property int videoCount: 0
    property bool loading: true
    property string errorText: ""

    // Paging: the uploads list fills in a page at a time as it's scrolled.
    property bool loadingMore: false
    property bool hasMore: true
    property int nextStart: 1
    readonly property int pageSize: 30
    property var seenIds: ({})   // video ids in the model, for dedup across the RSS + /videos merges

    property bool subscribed: {
        var subs = app.backend.subscriptions
        for (var i = 0; i < subs.length; i++)
            if (subs[i].id === page.channelId)
                return true
        return false
    }

    ListModel { id: videosModel; dynamicRoles: true }

    // Initial load: paint the latest ~15 from the channel's RSS feed instantly (spawn-free), then
    // fill the full header, durations and the rest of the uploads from the slower /videos fetch in
    // the background -- deduped by id, so the RSS videos are never re-added.
    function loadInitial() {
        app.backend.channelFeedRss(page.channelRef, function(res) {
            if (!page) return   // the page was popped before this async callback returned
            if (res && res.ok && res.items && res.items.length > 0) {
                var ch = res.channel
                if (ch) {
                    page.channelId = ch.id || page.channelId
                    if (ch.name) page.channelName = ch.name
                    if (ch.url) page.channelUrl = ch.url
                }
                videosModel.clear()
                page.seenIds = ({})
                for (var i = 0; i < res.items.length; i++)
                    page.addOrUpdate(res.items[i])
                page.loading = false
                page.hasMore = true            // the /videos pass confirms + sets real paging
                page.loadFullFirstPage(true)
            } else {
                page.loadFullFirstPage(false)  // no usable RSS (handle URL / empty) -> /videos only
            }
        })
    }

    // Insert a video, or update an already-shown one -- dedup by id so neither the background
    // /videos pass nor a later page re-adds a video the RSS pass already displayed. Fills in the
    // length (and live flag) once /videos supplies them.
    function addOrUpdate(it) {
        var idx = page.seenIds[it.id]
        if (idx !== undefined) {
            if (it.duration > 0) videosModel.setProperty(idx, "duration", it.duration)
            if (it.live) videosModel.setProperty(idx, "live", it.live)
        } else {
            page.seenIds[it.id] = videosModel.count
            videosModel.append(it)
        }
    }

    // The full first page from /videos. When RSS already painted (hadRss), this backfills the
    // header (avatar/subscribers/count) + durations and appends the uploads past the RSS window,
    // without disturbing what is shown or the scroll. When RSS was unavailable it is the sole
    // load, keeping the original empty-/topic-channel -> playlists behaviour.
    function loadFullFirstPage(hadRss) {
        app.backend.channelVideos(page.channelRef, 1, function(res) {
            if (!page) return   // the page was popped before this async callback returned
            page.loading = false
            // A channel with no Videos tab or no uploads opens its playlists instead
            // (Logic.channelFirstPage; the engine flags reason "no_videos_tab").
            var next = Logic.channelFirstPage(res, hadRss)
            if (next === "error") {
                page.errorText = qsTr("Could not load channel")
                return
            }
            if (!res || !res.ok) {
                if (next === "playlists")
                    page.openPlaylistsInstead()
                return                          // hadRss: keep the RSS list; scroll can retry /videos
            }
            var ch = res.channel
            if (ch) {
                page.channelId = ch.id || page.channelId
                page.channelName = ch.name || page.channelName
                page.channelUrl = ch.url || page.channelUrl
                if (ch.thumbnail) page.channelThumb = ch.thumbnail
                page.channelSubs = ch.subscribers || 0
                page.videoCount = ch.video_count || 0
            }
            if (next === "playlists") {         // after the header, so it passes the real name
                page.openPlaylistsInstead()
                return
            }
            var items = res.items || []
            if (!hadRss) {
                videosModel.clear()
                page.seenIds = ({})
            }
            for (var i = 0; i < items.length; i++)
                page.addOrUpdate(items[i])
            page.hasMore = !!res.has_more
            page.nextStart = 1 + page.pageSize
        })
    }

    function openPlaylistsInstead() {
        pageStack.replace(Qt.resolvedUrl("ChannelPlaylistsPage.qml"),
            { channelRef: page.channelRef, channelName: page.channelName })
    }

    // Later pages (scroll-to-load-more) -> append the next /videos page, deduped by id.
    function loadPage(start) {
        if (page.loadingMore || page.loading)
            return
        if (start <= 1) {                       // defensive: route any page-1 request through the full loader
            page.loadFullFirstPage(false)
            return
        }
        page.loadingMore = true
        app.backend.channelVideos(page.channelRef, start, function(res) {
            if (!page) return   // the page was popped before this async callback returned
            page.loadingMore = false
            if (!res || !res.ok)
                return
            var items = res.items || []
            for (var i = 0; i < items.length; i++)
                page.addOrUpdate(items[i])
            page.hasMore = !!res.has_more
            page.nextStart = start + page.pageSize
        })
    }

    Component.onCompleted: loadInitial()

    function fmtDur(sec) { return Logic.fmtDur(sec) }
    function fmtCount(n) { return Logic.fmtCount(n) }

    SilicaListView {
        id: listView
        anchors { fill: parent; bottomMargin: app.browseBottom + selectionBar.height }
        model: videosModel

        PullDownMenu {
            MenuItem {
                text: qsTr("Playlists")
                onClicked: pageStack.push(Qt.resolvedUrl("ChannelPlaylistsPage.qml"),
                    { channelRef: page.channelRef, channelName: page.channelName })
            }
        }

        // Page in more uploads when the list is scrolled to the end.
        onAtYEndChanged: {
            if (atYEnd && page.hasMore && !page.loadingMore && !page.loading
                    && videosModel.count > 0)
                page.loadPage(page.nextStart)
        }

        footer: Item {
            width: listView.width
            height: (page.loadingMore || page.hasMore) ? Theme.itemSizeLarge : 0
            BusyIndicator {
                anchors.centerIn: parent
                size: BusyIndicatorSize.Medium
                running: page.loadingMore
                visible: running
            }
        }

        header: Column {
            width: listView.width
            spacing: Theme.paddingLarge

            TubeHeader { selection:bulkSelection; title: qsTr("Channel") }

            // Row 1: profile picture + channel name together.
            Item {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                height: Math.max(avatar.height, nameLabel.height)
                visible: !page.loading && page.errorText.length === 0

                Image {
                    id: avatar
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: page.channelThumb == "" ? 0 : Theme.itemSizeMedium
                    height: width
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    asynchronous: true
                    sourceSize: Qt.size(width, height)   // #9: decode to avatar size, not full res
                    source: page.channelThumb
                }
                Label {
                    id: nameLabel
                    anchors {
                        left: avatar.right
                        leftMargin: page.channelThumb == "" ? 0 : Theme.paddingLarge
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    text: page.channelName
                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fontSizeMedium * app.textScale
                    color: Theme.primaryColor
                }
            }

            // Stats line, then the Subscribe action centred below it.
            Column {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                spacing: Theme.paddingMedium
                visible: !page.loading && page.errorText.length === 0

                Label {
                    width: parent.width
                    visible: text.length > 0
                    horizontalAlignment: Text.AlignHCenter
                    text: {
                        var parts = []
                        if (page.channelSubs > 0)
                            parts.push(qsTr("%1 subscribers").arg(page.fmtCount(page.channelSubs)))
                        // Only trust a count above the fetch window (a real metadata total,
                        // not the sliced page size).
                        if (page.videoCount > page.pageSize)
                            parts.push(qsTr("%1 videos").arg(page.fmtCount(page.videoCount)))
                        return parts.join("  ·  ")
                    }
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    font.pixelSize: Theme.fontSizeSmall * app.textScale
                    color: Theme.secondaryColor
                }
                TubeButton {
                    width:Math.min(implicitWidth,parent.width)
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: page.channelId.length > 0
                    enabled: !app.backend.privateSession
                    compact: true
                    emphasized: !page.subscribed
                    glyph: page.subscribed ? "unfollow" : "follow"
                    text: page.subscribed ? qsTr("Following") : qsTr("Follow")
                    onClicked: app.backend.toggleSubscription(
                        page.channelId, page.channelName, page.channelUrl, page.channelThumb)
                }
            }

            Label {
                visible: page.errorText.length > 0
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                color: Theme.errorColor
                font.pixelSize: Theme.fontSizeSmall * app.textScale
                text: page.errorText
            }

            TubeButton {
                width:Math.min(implicitWidth,parent.width-2*Theme.horizontalPageMargin)
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !page.loading && !page.errorText.length
                compact: true; glyph: "playlists"; text: qsTr("Playlists")
                onClicked: pageStack.push(Qt.resolvedUrl("ChannelPlaylistsPage.qml"), {channelRef:page.channelRef,channelName:page.channelName})
            }
            // Breathing room between the header and the first video row.
            Item { width: 1; height: Theme.paddingLarge }
        }

        delegate: ListItem {
            id: delegateItem
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(delegateItem.record)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(delegateItem.record); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width: listView.width
            readonly property var metrics: Logic.mediaRowMetrics(width,Theme.horizontalPageMargin,Theme.paddingMedium,app.iconActionSize,selectionInset,app.textScale,app.densityScale)
            property real thumbW: metrics.thumbnail
            property real thumbH: Math.round(thumbW * 9 / 16)
            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor, bulkSelection.contains(delegateItem.record) ? 0.17 : 0); visible:bulkSelection.active }
            property var record: Logic.videoRecord(model.id,model.title,model.uploader || page.channelName,model.duration,model.thumbnail,"youtube",page.channelId || model.channel_id || "", "")
            contentHeight: Math.max(thumbH, videoMetadata.height, overflow.height) + 2 * Theme.paddingSmall
            TubeIconAction {
                id: overflow; visible:!bulkSelection.active; width:visible ? app.iconActionSize : 0; z: 2
                anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                glyph: bulkSelection.active ? "selection" : "more"; label: bulkSelection.active ? qsTr("Toggle selection") : qsTr("Video actions"); showLabel: false
                onClicked: { if (bulkSelection.active) bulkSelection.toggle(delegateItem.record); else app.videoActions(delegateItem.record) }
            }

            Rectangle {
                id: vThumb
                anchors {
                    left: parent.left; leftMargin: Theme.horizontalPageMargin+delegateItem.selectionInset
                    verticalCenter: parent.verticalCenter
                }
                width: delegateItem.thumbW; height: delegateItem.thumbH
                radius: Theme.paddingMedium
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
                    anchors {
                        right: parent.right; bottom: parent.bottom
                        margins: Theme.paddingSmall / 2
                    }
                    radius: 3
                    color: "#C8000000"
                    width: durLabel.width + Theme.paddingSmall
                    height: durLabel.height + Theme.paddingSmall / 2
                    Label {
                        id: durLabel
                        anchors.centerIn: parent
                        text: page.fmtDur(model.duration)
                        color: "white"
                        font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
                    }
                }
            }
            TubeVideoMetadata {
                id: videoMetadata
                x: vThumb.x + vThumb.width + Theme.paddingMedium
                width: Math.max(1,parent.width-x-overflow.width-Theme.horizontalPageMargin-Theme.paddingSmall)
                anchors.verticalCenter: parent.verticalCenter
                headline: model.title; emphasized: delegateItem.highlighted
                byline: model.uploader || page.channelName
                details: {
                    var parts=[]
                    if (model.views > 0) parts.push(qsTr("%1 views").arg(page.fmtCount(model.views)))
                    if (model.posted) parts.push(model.posted)
                    return parts.join("  ·  ")
                }
            }
            onClicked: { if (bulkSelection.active) bulkSelection.toggle(delegateItem.record); else app.playItem(delegateItem.record,false,false) }
        }

        ViewPlaceholder {
            enabled: !page.loading && videosModel.count === 0 && page.errorText.length === 0
            text: qsTr("No videos")
        }

        VerticalScrollDecorator { }
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.loading
    }
}
