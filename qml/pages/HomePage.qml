// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/HomePage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// Chronological YouTube feed. Other providers remain available through Search and Following.
TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "videos"
        available: feedModel.count
        getRows: function(){return Logic.modelRows(feedModel,function(r){return Logic.videoRecord(r.id,r.title,r.uploader,r.duration,r.thumbnail,"youtube",r.channel_id || "", "")})}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    allowedOrientations: Orientation.All

    readonly property bool tubeHome: true
    readonly property bool tubeRoot: true
    property string tubeSection: "home"
    property bool loading: true
    // A network revalidation is in flight (explicit Refresh OR a stale-while-revalidate background
    // refresh). Drives the pulsing pulley indicator so the user can see the feed is updating even
    // when the list is already populated (page.loading only covers the empty first-load case).
    property bool refreshing: false
    property bool feedFailed: false
    property int feedRequestSerial: 0
    property int lastSubsCount: -1

    ListModel { id: feedModel }

    function fmtDur(sec) { return Logic.fmtDur(sec) }
    function fmtCount(n) { return Logic.fmtCount(n) }

    function loadFeed(force) {
        var serial = ++page.feedRequestSerial
        if (feedModel.count === 0)
            page.loading = true
        if (force)                       // an explicit Refresh — pulse the pulley while it runs
            page.refreshing = true
        // A user-driven load (pull-to-refresh) forces EVERY channel; the initial load just reads
        // the cache (stale-while-revalidate) and lets the background refresh handle due channels.
        app.backend.subscriptionFeed(force, force, function(res) {
            if (!page || serial !== page.feedRequestSerial) return
            page.loading = false
            page.feedFailed = !res || res.ok !== true
            page.refreshing = false
            page.lastSubsCount = app.backend.subscriptions.length
            if (page.feedFailed) {
                if (feedModel.count > 0) app.showToast(qsTr("Couldn’t refresh. Showing saved uploads."))
                return
            }
            feedModel.clear()
            var items = (res && res.items) ? res.items : []
            for (var i = 0; i < items.length; i++)
                feedModel.append(items[i])
            // Stale-while-revalidate: the response may be a cached (even hours-old) feed shown
            // instantly on a cold launch. If it's stale, fetch a fresh one in the background and
            // swap it in silently — so the user never stares at a spinner while a refresh runs.
            // The length/Shorts backfill runs AFTER that refresh (both share one lane, in call
            // order) — queued first, it used to hold the refresh behind the whole classification.
            if (!force && res && res.cached && res.stale)
                page.refreshFeedInBackground()
            else if (feedModel.count > 0)
                // RSS carries no video length or Shorts flag — backfill both in the background so
                // the length badges appear a beat after the feed and any Shorts drop out.
                page.fillDurations(force)
        })
    }

    // Background refresh (no spinner). Repopulates only when the feed actually changed up top, so
    // an unchanged feed doesn't reset the user's scroll position out from under them.
    function refreshFeedInBackground() {
        var serial = page.feedRequestSerial
        page.refreshing = true
        app.backend.subscriptionFeed(true, false, function(res) {   // DUE channels only (adaptive TTL)
            if (!page || serial !== page.feedRequestSerial) return
            page.refreshing = false     // clear first — the early returns below must not leave it set
            var items = (res && res.items) ? res.items : []
            if (items.length === 0)
                return
            // Repopulate only if the id SEQUENCE actually changed — catches any new / removed /
            // reordered video anywhere in the list (not just a new top one), while still skipping a
            // true no-op so an unchanged feed doesn't reset the user's scroll.
            var shown = []
            for (var j = 0; j < feedModel.count; j++)
                shown.push(feedModel.get(j).id)
            if (Logic.feedChanged(shown, items)) {
                feedModel.clear()
                for (var i = 0; i < items.length; i++)
                    feedModel.append(items[i])
            }
            page.fillDurations(false)   // RSS rows carry no length/Shorts flag → backfill (cheap no-op
                                        // when everything is already classified)
        })
    }

    // RSS has no video length or Shorts flag; pull both from yt-dlp in the background. Drop the
    // durations into the rows so the length badges appear a moment after the feed, and remove any
    // row now known to be a Short (channel /shorts-tab membership — reliable regardless of length).
    function fillDurations(force) {
        app.backend.feedDurations(force, function(map, shorts) {
            var rows = []
            for (var r = 0; r < feedModel.count; r++) {
                var it = feedModel.get(r)
                rows.push({ id: it.id, duration: it.duration })
            }
            // Edits come in descending index order, so a removal never shifts a later one.
            var edits = Logic.feedBackfill(rows, map, shorts, app.backend.hideShorts)
            for (var i = 0; i < edits.length; i++) {
                if (edits[i].remove)
                    feedModel.remove(edits[i].index)
                else
                    feedModel.setProperty(edits[i].index, "duration", edits[i].duration)
            }
        })
    }

    Component.onCompleted: loadFeed(false)

    // Rebuild when the subscription set actually changes (subscribe/unsubscribe, or the
    // list finishing its initial load), not on every return to the page.
    Connections {
        target: app.backend
        onSubscriptionsChanged:
            if (app.backend.subscriptions.length !== page.lastSubsCount)
                page.loadFeed(false)
    }

    // Settings → hide Shorts / hide watched: the engine filters on read, so re-reading the cached
    // feed (no forced network refresh) applies the toggle. Skipped while the first load is in flight
    // (the settings load at startup also flips these) so it can't double-fire the launch refresh.
    Connections {
        target: app.backend
        onHideShortsChanged: if (!page.loading) page.loadFeed(false)
        onHideWatchedChanged: if (!page.loading) page.loadFeed(false)
    }

    SilicaListView {
        id: listView
        anchors { fill: parent; bottomMargin: app.browseBottom + selectionBar.height }
        model: feedModel

        PullDownMenu {
            // Only shown while yt-dlp is missing — without it the app can't resolve or
            // download anything, so make installing it a one-tap action right here.
            MenuItem {
                visible: !app.backend.ready
                text: app.backend.installing
                      ? qsTr("Installing yt-dlp… %1%").arg(Math.round(app.backend.installPct))
                      : qsTr("Install yt-dlp")
                enabled: !app.backend.installing
                onClicked: {
                    app.backend.installYtdlp()
                    pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
                }
            }
            MenuItem {
                text: qsTr("Search")
                onClicked: pageStack.push(Qt.resolvedUrl("SearchPage.qml"))
            }
            MenuItem {
                text: page.refreshing ? qsTr("Refreshing…") : qsTr("Refresh")
                enabled: !page.refreshing        // don't stack a second forced walk over a live one
                onClicked: page.loadFeed(true)
            }
        }

        header: Column {
            width: listView.width
            spacing: Theme.paddingSmall
            TubeHeader {
                rootPage: true; settings: true; brand: true; selection: bulkSelection
                title: qsTr("TubeFish")
                refreshAvailable: !page.loading; refreshing: page.refreshing
                onRefreshClicked: page.loadFeed(true)
            }
            TubeActionRow {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                visible: !bulkSelection.active
                glyph: "search"; title: qsTr("Search or paste a link")
                onClicked: app.navigateTo("search")
            }
            TubeButton {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                visible: !bulkSelection.active && (!app.backend.ready || !app.backend.ffmpegReady)
                compact: true; glyph: "play"
                text: app.backend.installing || app.backend.ffmpegInstalling ? qsTr("Preparing playback tools…") : qsTr("Set up playback")
                onClicked: pageStack.push(Qt.resolvedUrl("ProvidersPage.qml"))
            }
            Item {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                height: Math.max(Theme.itemSizeSmall, following.height)
                Label {
                    anchors { left: parent.left; right: following.left; rightMargin: Theme.paddingSmall; verticalCenter: parent.verticalCenter }
                    text: qsTr("Latest from YouTube"); elide: Text.ElideRight
                    font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
                    font.weight: Font.Medium; color: app.textMuted
                }
                TubeButton {
                    id: following
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: visible ? Math.min(implicitWidth, parent.width * 0.52) : 0
                    visible: !bulkSelection.active
                    compact: true; glyph: "channels"; text: qsTr("Following")
                    onClicked: app.navigateTo("subscriptions")
                }
            }
        }

        delegate: ListItem {
            id: item
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(item.record)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(item.record); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width: listView.width
            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor, bulkSelection.contains(item.record) ? 0.17 : 0); visible:bulkSelection.active }
            property var record: Logic.videoRecord(model.id,model.title,model.uploader,model.duration,model.thumbnail,"youtube",model.channel_id || "","")
            readonly property var metrics: Logic.mediaRowMetrics(width, Theme.horizontalPageMargin, Theme.paddingMedium, app.iconActionSize, selectionInset, app.textScale, app.densityScale)
            property real thumbW: metrics.thumbnail
            property real thumbH: Math.round(thumbW * 9 / 16)
            contentHeight: Math.max(thumbH, cardMetadata.height, overflow.height) + 2 * Theme.paddingMedium * app.densityScale

            TubeArtwork {
                id: vThumb
                anchors {
                    left: parent.left; leftMargin: Theme.horizontalPageMargin+item.selectionInset
                    verticalCenter: parent.verticalCenter
                }
                width: item.thumbW; height: item.thumbH
                source: model.thumbnail || ""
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
            TubeIconAction {
                id: overflow; visible:!bulkSelection.active; width:visible ? app.iconActionSize : 0;
                anchors { right:parent.right; rightMargin:Theme.horizontalPageMargin }
                y: cardMetadata.y
                glyph: bulkSelection.active ? (bulkSelection.contains(item.record) ? "check" : "plus") : "more"; label:bulkSelection.active ? qsTr("Toggle selection") : qsTr("Video actions"); showLabel:false
                onClicked: { if (bulkSelection.active) bulkSelection.toggle(item.record); else app.videoActions(item.record) }
            }
            TubeVideoMetadata {
                id: cardMetadata
                x: vThumb.x + vThumb.width + Theme.paddingMedium
                y: Math.max(0, (parent.height - height) / 2)
                width: Math.max(1, parent.width - x - Theme.horizontalPageMargin - overflow.width - Theme.paddingSmall)
                titleSize: Theme.fontSizeSmall
                headline: model.title || ""
                byline: model.uploader || ""
                emphasized: item.highlighted
                details: {
                    var parts = []
                    if (model.views > 0) parts.push(qsTr("%1 views").arg(page.fmtCount(model.views)))
                    if (model.posted) parts.push(model.posted)
                    return parts.join("  ·  ")
                }
            }

            onClicked: { if (bulkSelection.active) bulkSelection.toggle(item.record); else app.playItem(item.record,false,false) }
        }

        footer: TubeEmptyState {
            width: listView.width
            height: feedModel.count === 0 ? Math.max(implicitHeight, listView.height - (listView.headerItem ? listView.headerItem.height : 0)) : 0
            visible: feedModel.count === 0
            busy: page.loading
            glyph: "subscriptions"
            title: page.loading ? qsTr("Loading your feed…") : page.feedFailed ? qsTr("Couldn’t load your feed") : qsTr("Your feed starts here")
            message: page.loading ? "" : app.backend.subscriptions.length === 0 ? qsTr("Follow YouTube channels to see their latest uploads here. Browse every source in Search.") : qsTr("There are no recent uploads to show. Try refreshing or find another channel.")
            actionText: page.feedFailed || app.backend.subscriptions.length > 0 ? qsTr("Refresh feed") : qsTr("Find channels")
            onTriggered: if (page.feedFailed || app.backend.subscriptions.length > 0) page.loadFeed(true); else app.navigateTo("search", "channel")
        }
        VerticalScrollDecorator {}
    }
}
