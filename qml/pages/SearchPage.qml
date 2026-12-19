// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/SearchPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "videos"
        available: page.searchKind === "video" ? resultsModel.count : 0
        getRows: function(){return Logic.modelRows(resultsModel,function(r){return Logic.videoRecord(r.id,r.title,r.uploader,r.duration,r.thumbnail,page.sourceKey,r.channel_id || "",page.sourceKey === "peertube" ? (r.instance || app.backend.peerTubeInstance) : "")})}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    allowedOrientations: Orientation.All

    readonly property bool tubeRoot: true
    readonly property string tubeSection: "search"
    readonly property bool compactResults: app.backend.uiDensity === "compact"
    property string sourceKey: "youtube"
    property string requestedKind: ""
    property bool focusSearchOnActivation: false
    Component.onCompleted: {
        page.chooseSource(app.backend.defaultSearchSource)
        if (requestedKind.length) page.chooseKind(requestedKind)
    }
    Timer {
        interval: 0
        running: page.focusSearchOnActivation && page.status === PageStatus.Active
        onTriggered: {
            page.focusSearchOnActivation = false
            searchField.forceActiveFocus()
            Qt.inputMethod.show()
        }
    }
    property int requestSerial: 0
    property bool loading: false
    property bool loadingMore: false       // paging in the next page of results
    property bool hasMore: false           // another page is (probably) available
    property int pageSize: 15
    property int nextStart: 1              // 1-based index of the next page's first result
    property string statusText: ""
    property bool statusError: false
    property bool moreFailed: false
    property string searchKind: "video"   // video | channel | playlist
    property string lastQuery: ""
    property string queryText: ""          // live text of the search field (see suggestTimer)
    property var suggestions: []           // autocomplete terms while typing
    property bool suggestBlocked: false    // true after a submit → suppress suggestions until next keystroke
    property var seenIds: ({})             // dedup set across paged results (reset per query)

    // Search filters (video kind only) — values are yt `sp` codes; 0 = unset.
    property int fSort: 0    // 0 relevance · 1 rating · 2 upload date · 3 view count
    property int fDate: 0    // 0 any · 2 today · 3 week · 4 month · 5 year
    property int fDur: 0     // 0 any · 1 <4min · 2 >20min · 3 4-20min
    property string fShorts: "all"
    readonly property bool shortsOnly: !app.backend.hideShorts && fShorts === "only"
    readonly property bool filtersActive: fSort > 0 || fDate > 0 || fDur > 0 || shortsOnly
    function filterObj() { return { sort: page.fSort, date: page.fDate, dur: page.fDur, shorts: page.shortsOnly ? "only" : "all" } }
    // Re-run the current query when a filter changes (video kind only; no-op before a first search).
    function applyFilters() {
        if (page.sourceKey !== "youtube" || page.searchKind !== "video" || page.lastQuery.length === 0)
            return
        page.statusText = ""
        page.statusError = false
        page.hasMore = false
        page.nextStart = 1
        page.loadResults(1)
    }

    function chooseSource(key) {
        if (page.sourceKey === key) return
        bulkSelection.clear()
        page.sourceKey = key
        page.searchKind = "video"
        page.requestSerial++
        page.loading = false; page.loadingMore = false; page.hasMore = false
        suggestTimer.stop(); page.suggestBlocked = true
        page.suggestions = []; page.statusText = ""; page.statusError = false; resultsModel.clear()
        page.lastQuery = ""    // switching providers must never forward the last query
    }
    function chooseKind(kind) {
        if (kind === "channel" && page.sourceKey === "archive") page.chooseSource("youtube")
        if (page.searchKind === kind) return
        searchField.focus = false
        Qt.inputMethod.hide()
        suggestTimer.stop()
        page.suggestBlocked = true
        page.suggestions = []
        bulkSelection.clear()
        page.searchKind = kind
        if (page.lastQuery.length > 0) {
            page.statusText = ""; page.statusError = false; page.hasMore = false; page.nextStart = 1
            page.loadResults(1)
        }
    }
    Component {
        id: sourcePicker
        TubePage {
            allowedOrientations: Orientation.All
            property bool hideDock: true
            SilicaFlickable {
                anchors.fill: parent
                contentHeight: sources.height + Theme.paddingLarge
                Column {
                    id: sources
                    width: parent.width; spacing: Theme.paddingSmall
                    TubeHeader { title: qsTr("Video source") }
                    Repeater {
                        model: [{key:"youtube",title:qsTr("YouTube")},{key:"peertube",title:qsTr("PeerTube")},
                                {key:"dailymotion",title:qsTr("Dailymotion")},{key:"archive",title:qsTr("Internet Archive")}]
                        TubeActionRow { x: Theme.horizontalPageMargin; width: parent.width-2*x; glyph: page.sourceKey===modelData.key ? "check" : "play"; title:modelData.title
                            onClicked: { page.chooseSource(modelData.key); pageStack.pop() } }
                    }
                }
                VerticalScrollDecorator {}
            }
        }
    }
    function runSearch(q) {
        q = (q || "").trim()
        if (!q.length) return
        if (/^https?:\/\//i.test(q)) {
            searchField.focus = false
            Qt.inputMethod.hide()
            app.routeUrl(q)
            return
        }
        // Submitting hides autocomplete and keeps it hidden until the user types again — kill any
        // pending debounce and block a still-in-flight suggest reply from repopulating the list.
        searchField.focus = false
        Qt.inputMethod.hide()
        suggestTimer.stop()
        page.suggestBlocked = true
        page.suggestions = []
        page.lastQuery = q
        page.statusText = ""
        page.statusError = false
        page.hasMore = false
        page.nextStart = 1
        page.loadResults(1)
    }

    // Fetch one page. start<=1 clears + shows the big spinner; later pages append and show the
    // footer spinner. Callback-scoped + query-guarded so a stale page can't clobber the list.
    function loadResults(start) {
        if (start > 1 && page.loadingMore)   // don't stack page-fetches; a fresh search always runs
            return
        var q = page.lastQuery, kind = page.searchKind, source = page.sourceKey
        var serial = ++page.requestSerial
        page.moreFailed = false
        page.statusError = false
        page.statusText = ""
        if (start > 1) page.loadingMore = true
        else { bulkSelection.clear(); page.loading = true; page.loadingMore = false; resultsModel.clear() }
        var complete = function(res) {
            // Ignore a reply for a page that's since been destroyed (navigated away before it
            // landed → `page` is null), or for a query/kind the user has since changed.
            if (!page || serial !== page.requestSerial || source !== page.sourceKey || q !== page.lastQuery || kind !== page.searchKind)
                return
            page.loading = false
            page.loadingMore = false
            if (!res || !res.ok) {
                if (start <= 1) {
                    page.statusText = qsTr("Search failed. Try again.")
                    page.statusError = true
                } else page.moreFailed = true
                return
            }
            if (start <= 1) {
                resultsModel.clear()
                page.seenIds = ({})     // reset the dedup set for a fresh query
            }
            // ytsearch pagination can hand back overlapping windows; dedup by id/url so the same
            // video never appears twice. If a "load more" page adds nothing new, we've hit the
            // end of usefully-distinct results — stop paging rather than repeat forever.
            var fresh = Logic.dedupPage(res.items, page.seenIds)
            page.seenIds = fresh.seen
            for (var i = 0; i < fresh.items.length; i++)
                resultsModel.append(fresh.items[i])
            page.hasMore = Logic.searchHasMore(res.has_more, start, fresh.items.length)
            page.nextStart = start + page.pageSize
        }
        if (source === "youtube") app.backend.searchPage(q, kind, start, (kind === "video" ? page.filterObj() : null), complete)
        else if (kind === "channel") app.backend.searchCreators(source,q,start,complete)
        else app.backend.searchSource(source, q, start, complete)
    }

    function fmtDur(sec) { return Logic.fmtDur(sec) }
    function fmtCount(n) { return Logic.fmtCount(n) }

    ListModel { id: resultsModel; dynamicRoles: true }

    // Debounced autocomplete: refetch ~300ms after the last keystroke, ignore stale replies.
    Timer {
        id: suggestTimer
        interval: 300
        onTriggered: {
            if (page.suggestBlocked || !app.backend.searchSuggestions || app.backend.privateSession || page.sourceKey !== "youtube") return
            var q = page.queryText
            if (q.length === 0) { page.suggestions = []; return }
            app.backend.suggest(q, function(list) {
                if (page && page.queryText === q && !page.suggestBlocked && page.sourceKey === "youtube" && !app.backend.privateSession) page.suggestions = list
            })
        }
    }

    // Search controls live OUTSIDE the ListView. As a list header the SearchField lost active focus
    // every time results arrived (the view re-lays-out its header), which dropped the keyboard;
    // keeping it out lets it hold focus while the user is typing.
    SilicaFlickable {
        id: controls
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Math.min(topArea.height, Math.max(Theme.itemSizeMedium * 2, (page.height - app.browseBottom) * 0.48))
        contentHeight: topArea.height
        clip: true
        z: 2
        Column {
            id: topArea
            width: controls.width
            spacing: app.uiPaddingSmall

            TubeHeader { title: qsTr("Search"); rootPage:true; settings:true; selection:bulkSelection
                filterAvailable:page.sourceKey === "youtube" && page.searchKind === "video"
                filterActive:page.filtersActive
                onFilterClicked:{
                    searchField.focus=false; Qt.inputMethod.hide()
                    app.openSheet(Qt.resolvedUrl("TubeSearchFilterSheet.qml"), {
                        sortCode:page.fSort,dateCode:page.fDate,lengthCode:page.fDur,
                        shortsMode:page.shortsOnly ? "only" : "all",
                        applied:function(s,d,l,h){page.fSort=s;page.fDate=d;page.fDur=l;page.fShorts=h;page.applyFilters()}
                    })
                }
            }

            Row {
                width: parent.width-Theme.horizontalPageMargin
                spacing: Theme.paddingSmall
                SearchField {
                    id: searchField
                    width: parent.width - submitSearch.width - Theme.paddingSmall
                    font.pixelSize: Theme.fontSizeSmall*app.textScale
                    placeholderText: page.searchKind === "channel" ? qsTr("Search channels") : page.searchKind === "playlist" ? qsTr("Search playlists") : qsTr("Search or paste link")
                    EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                    EnterKey.onClicked: page.runSearch(text)
                    onTextChanged: {
                        page.queryText = text
                        page.suggestBlocked = false   // user is typing again → allow suggestions
                        if (text.length === 0) { page.suggestions = []; suggestTimer.stop() }
                        else suggestTimer.restart()
                    }
                }
                TubeButton {
                    id: submitSearch
                    anchors.verticalCenter: searchField.verticalCenter
                    compact: true; emphasized: true; glyph:"search"; text:""; width:app.iconActionSize
                    Accessible.name:qsTr("Search")
                    enabled: searchField.text.trim().length > 0
                    onClicked: page.runSearch(searchField.text)
                }
            }

            Item {
                id: scopeControls
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                visible: !bulkSelection.active
                readonly property var kinds: page.sourceKey === "youtube"
                    ? [{key:"video",title:qsTr("Videos")},{key:"channel",title:qsTr("Channels")},{key:"playlist",title:qsTr("Playlists")}]
                    : page.sourceKey === "archive" ? [] : [{key:"video",title:qsTr("Videos")},{key:"channel",title:qsTr("Channels")}]
                readonly property bool inlineTabs: sourceButton.implicitWidth + app.uiPaddingSmall + typeTabs.minimumWidth <= width
                height: Math.max(sourceButton.height,inlineTabs && typeTabs.visible ? typeTabs.height : 0) + (typeTabs.visible && !inlineTabs ? typeTabs.height : 0) + app.uiPaddingSmall
                TubeButton {
                    id: sourceButton
                    width: Math.min(implicitWidth,scopeControls.width)
                    compact: true; wrapText: true; trailingGlyph: "chevron"
                    glyph: page.sourceKey === "youtube" || page.sourceKey === "peertube" ? page.sourceKey : "source"
                    text: ({youtube:qsTr("YouTube"),peertube:qsTr("PeerTube"),dailymotion:qsTr("Dailymotion"),archive:qsTr("Internet Archive")})[page.sourceKey]
                    onClicked: { searchField.focus = false; Qt.inputMethod.hide(); pageStack.push(sourcePicker) }
                }
                TubeTabs {
                    id: typeTabs
                    visible: scopeControls.kinds.length > 0
                    x: scopeControls.inlineTabs ? sourceButton.width + app.uiPaddingSmall : 0
                    y: scopeControls.inlineTabs ? 0 : sourceButton.height
                    width: scopeControls.width - x
                    options: scopeControls.kinds; current: page.searchKind
                    onChosen: page.chooseKind(key)
                }
            }
            Label {
                visible: page.sourceKey === "youtube" && page.searchKind === "video" && page.filtersActive && !bulkSelection.active
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                text: [({0:qsTr("Relevance"),1:qsTr("Rating"),2:qsTr("Upload date"),3:qsTr("View count")})[page.fSort] || qsTr("Filtered"),
                       ({0:"",2:qsTr("Today"),3:qsTr("This week"),4:qsTr("This month"),5:qsTr("This year")})[page.fDate],
                       ({0:"",1:qsTr("Under 4 minutes"),2:qsTr("Over 20 minutes"),3:qsTr("4–20 minutes")})[page.fDur],
                       page.shortsOnly ? qsTr("Shorts only") : ""].filter(function(v){return !!v}).join(" · ")
                wrapMode: Text.Wrap; color: app.textMuted
                font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            }
        }
        VerticalScrollDecorator {}
    }

    // Autocomplete overlay. Sits above the results (z:3) and anchors to the fixed top area, so the
    // suggestions "slot in" below the search field instead of rendering inside — and scrolling with —
    // the results list (which pushed them off-screen / made them appear to open upwards). The results
    // list is hidden while this is visible so it reads as a clean suggestion view.
    SilicaListView {
        id: suggestList
        anchors { top: controls.bottom; bottom: parent.bottom; bottomMargin: app.browseBottom
                  left: parent.left; right: parent.right }
        z: 3
        visible: page.suggestions.length > 0
        model: page.suggestions
        clip: true
        delegate: BackgroundItem {
            width: suggestList.width
            height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
            TubeNavIcon {
                id: sIcon
                anchors {
                    left: parent.left; leftMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                kind: "search"
                width: Theme.iconSizeSmall; height: width
                opacity: 0.5
            }
            Label {
                anchors {
                    left: sIcon.right; leftMargin: Theme.paddingMedium
                    right: parent.right; rightMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                text: modelData
                truncationMode: TruncationMode.Fade
                font.pixelSize: Theme.fontSizeSmall * app.textScale
                textFormat: Text.PlainText
                color: highlighted ? Theme.highlightColor : app.textInk
            }
            onClicked: {
                searchField.text = modelData
                page.runSearch(modelData)
            }
        }
        VerticalScrollDecorator { }
    }

    SilicaListView {
        id: listView
        anchors { top: controls.bottom; bottom: parent.bottom; bottomMargin: app.browseBottom + selectionBar.height
                  left: parent.left; right: parent.right }
        model: resultsModel
        // Hide the results while suggestions are up so they don't show through underneath.
        visible: page.suggestions.length === 0
        // Clip to bounds: the search controls live in the fixed `topArea` above (with no opaque
        // background), so without clipping the rows render up into that area — you'd see thumbnails/
        // titles ghosting behind the search field + kind combo, and rows would "pop" in/out as they
        // were culled at the top edge instead of sliding cleanly under it.
        clip: true
        // Keep a screen's worth of delegates realised above/below the viewport so rows don't blank
        // out the instant they cross the edge while scrolling (bug: videos "disappeared right away").
        cacheBuffer: Math.round(height * 2)

        // Page in more results when scrolled to the end (mirrors ChannelPage).
        onAtYEndChanged: {
            if (atYEnd && page.hasMore && !page.moreFailed && !page.loadingMore && !page.loading
                    && resultsModel.count > 0)
                page.loadResults(page.nextStart)
        }

        footer: Column {
            width: listView.width
            TubeEmptyState {
                width: parent.width
                visible: resultsModel.count === 0
                height: visible ? (page.compactResults ? implicitHeight : Math.max(implicitHeight, listView.height)) : 0
                busy: page.loading
                glyph: page.statusError ? "external" : "search"
                title: page.loading ? qsTr("Searching…") : page.statusError ? qsTr("Search couldn’t finish") : page.lastQuery.length ? qsTr("No results") : qsTr("Find your next video")
                message: page.loading ? "" : page.statusError ? qsTr("Check your connection and try again.") : page.lastQuery.length ? qsTr("Try another search, source or filter.") : qsTr("Search videos, channels and playlists, or paste a video link.")
                actionText: page.statusError ? qsTr("Try again") : ""
                onTriggered: page.loadResults(1)
            }
            Item {
                width: parent.width
                height: visible ? Theme.itemSizeMedium + Theme.paddingLarge : 0
                visible: resultsModel.count > 0 && (page.loadingMore || page.hasMore || page.moreFailed)
                BusyIndicator { anchors.centerIn: parent; size: BusyIndicatorSize.Small; running: page.loadingMore }
                TubeButton {
                    anchors.centerIn: parent
                    visible: !page.loadingMore
                    text: page.moreFailed ? qsTr("Retry loading more") : qsTr("Load more")
                    onClicked: page.loadResults(page.nextStart)
                }
            }
        }

        delegate: ListItem {
            id: item
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession && page.searchKind==="video") bulkSelection.begin(item.record)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(item.record); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width: listView.width
            property bool isChannel: model.type === "channel"
            property bool isPlaylist: model.type === "playlist"
            property bool external: page.sourceKey !== "youtube"
            property var record: Logic.videoRecord(vidId,vidTitle,vidUploader,vidDuration,vidThumb,page.sourceKey,creatorKey,page.sourceKey === "peertube" ? (model.instance || app.backend.peerTubeInstance) : "")
            property string creatorKey: model.channel_id || ""
            property string vidId: model.id
            property string vidTitle: model.title
            property string vidUploader: model.uploader || ""
            property real vidDuration: model.duration || 0
            property string vidThumb: model.thumbnail || ""
            readonly property var metrics: Logic.mediaRowMetrics(width, Theme.horizontalPageMargin, Theme.paddingMedium, app.iconActionSize, selectionInset, app.textScale, app.densityScale)
            property real thumbW: metrics.thumbnail
            property real thumbH: Math.round(thumbW * 9 / 16)
            contentHeight: isChannel ? Math.max(Theme.itemSizeMedium*app.densityScale, channelMetadata.height + 2 * Theme.paddingSmall)
                                     : Math.max(thumbH, videoMetadata.height+quick.height, overflow.height) + 2 * Theme.paddingMedium * app.densityScale

            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor,bulkSelection.contains(item.record) ? 0.17 : 0); visible:bulkSelection.active }
            // The three-dot button is the common action entry point. No legacy menu.
            // ---- Video result: 16:9 thumbnail (with duration badge) + title/uploader ----
            Item {
                anchors.fill: parent
                visible: !item.isChannel

                TubeArtwork {
                    id: vThumb
                    anchors {
                        left: parent.left; leftMargin: Theme.horizontalPageMargin+item.selectionInset
                        verticalCenter: parent.verticalCenter
                    }
                    width: item.thumbW; height: item.thumbH
                    source: item.isChannel ? "" : (model.thumbnail || "")
                    glyph: item.isPlaylist ? "playlist" : "play"
                    WatchOverlay {
                        anchors.fill: parent
                        videoId: item.isChannel ? "" : (model.id || "")
                        live: !item.isChannel && !!model.live
                    }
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
                    y: Math.max(app.uiPaddingSmall,(item.contentHeight-height-quick.height)/2)
                    x: vThumb.x + vThumb.width + Theme.paddingMedium
                    width: Math.max(1, parent.width - x - overflow.width - Theme.horizontalPageMargin - Theme.paddingSmall)
                    headline: item.vidTitle
                    byline: item.vidUploader
                    emphasized: item.highlighted
                    details: {
                        var parts = []
                        if (item.isPlaylist) parts.push(model.count > 0 ? qsTr("%1 videos").arg(model.count) : qsTr("Playlist"))
                        if (item.external) parts.push(({peertube:"PeerTube",dailymotion:"Dailymotion",archive:"Internet Archive"})[page.sourceKey] || page.sourceKey)
                        if (model.views > 0) parts.push(qsTr("%1 views").arg(page.fmtCount(model.views)))
                        if (model.posted) parts.push(model.posted)
                        return parts.join("  ·  ")
                    }
                }
            }

            TubeQuickActions {
                id:quick; z:3; x:videoMetadata.x; width:videoMetadata.width
                y:videoMetadata.y+videoMetadata.height
                record:item.record; publishedPlaylist:item.isPlaylist
                visible:!page.compactResults && !item.isChannel && !bulkSelection.active && allowed
            }
            // ---- Channel result: avatar + name (+ subscriber count) ----
            Item {
                anchors.fill: parent
                visible: item.isChannel

                TubeArtwork {
                    id: cAvatar
                    anchors {
                        left: parent.left; leftMargin: Theme.horizontalPageMargin
                        verticalCenter: parent.verticalCenter
                    }
                    width: Theme.itemSizeMedium; height: width
                    cornerRadius: width / 2
                    glyph: "channels"
                    source: item.isChannel ? (model.thumbnail || "") : ""
                }
                TubeVideoMetadata {
                    id: channelMetadata
                    x: cAvatar.x + cAvatar.width + Theme.paddingMedium
                    width: Math.max(1, parent.width - x - overflow.width - Theme.horizontalPageMargin - Theme.paddingSmall)
                    anchors.verticalCenter: parent.verticalCenter
                    headline: item.vidTitle
                    titleSize: Theme.fontSizeSmall
                    emphasized: item.highlighted
                    details: model.subscribers > 0 ? qsTr("%1 subscribers").arg(page.fmtCount(model.subscribers)) : ""
                }
            }

            TubeIconAction {
                id: overflow
                z: 2
                anchors { right:parent.right; rightMargin:Theme.horizontalPageMargin; verticalCenter:parent.verticalCenter }
                visible: !bulkSelection.active
                width: visible ? Theme.itemSizeSmall : 0
                glyph:bulkSelection.active ? "selection" : item.isChannel ? (app.backend.isFollowing(page.sourceKey,item.creatorKey || item.vidId,item.record.instance) ? "unfollow" : "follow") : "more"
                label:bulkSelection.active ? qsTr("Toggle selection") : item.isChannel ? (app.backend.isFollowing(page.sourceKey,item.creatorKey || item.vidId,item.record.instance) ? qsTr("Unfollow") : qsTr("Follow")) : item.isPlaylist ? qsTr("Playlist actions") : qsTr("Video actions")
                showLabel:false
                selected: item.isChannel && app.backend.isFollowing(page.sourceKey,item.creatorKey || item.vidId,item.record.instance)
                enabled:!item.isChannel || !app.backend.privateSession
                onClicked: {
                    if (bulkSelection.active) bulkSelection.toggle(item.record)
                    else if (item.isChannel) app.backend.toggleCreator(page.sourceKey,item.creatorKey || item.vidId,item.vidTitle,item.record.instance,item.vidThumb,model.url || "")
                    else if (item.isPlaylist) app.openSheet(Qt.resolvedUrl("TubePlaylistActionsSheet.qml"), {record:{id:item.vidId,title:item.vidTitle}})
                    else app.videoActions(item.record)
                }
            }
            onClicked: {
                if (bulkSelection.active) { bulkSelection.toggle(item.record); return }
                if (item.isChannel) {
                    if (item.external) app.openCreator({source:page.sourceKey,creator:item.creatorKey || item.vidId,uploader:item.vidTitle,instance:item.record.instance})
                    else pageStack.push(Qt.resolvedUrl("ChannelPage.qml"),{channelRef:model.url || model.id,channelName:model.title,channelId:model.id,channelThumb:model.thumbnail || ""})
                } else if (item.isPlaylist) pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"), {ytRef:item.vidId,playlistTitle:item.vidTitle})
                else app.playItem(item.record,false,false)
            }
        }

        VerticalScrollDecorator { }
    }

}
