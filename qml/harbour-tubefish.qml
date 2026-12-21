// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/harbour-fintube.qml.
import QtQuick 2.0
import QtMultimedia 5.6
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0
import TubeFish 1.0
import "pages"
import "cover"
import "logic.js" as Logic
import "IconDefinitions.js" as Icons

ApplicationWindow {
    id: app

    // Ordinary pages inherit the system ambience; a plain surface remains optional.
    function blend(a,b,f) { return Qt.rgba(a.r*(1-f)+b.r*f,a.g*(1-f)+b.g*f,a.b*(1-f)+b.b*f,1) }
    readonly property bool uiDark: Theme.colorScheme === Theme.LightOnDark
    readonly property color uiInk: Theme.primaryColor
    readonly property color uiCanvas: blend(uiDark ? Theme.darkPrimaryColor : Theme.lightPrimaryColor,Theme.highlightColor,0.06)
    readonly property color uiSurface: blend(uiCanvas,uiInk,uiDark ? 0.055 : 0.045)
    readonly property color uiSurfaceRaised: blend(uiCanvas,uiInk,0.10)
    readonly property color uiMuted: blend(uiCanvas,uiInk,0.74)
    readonly property color uiLine: blend(uiCanvas,uiInk,0.13)
    readonly property color uiAccent: Theme.highlightColor
    readonly property string iconStyle: backend.uiIconStyle
    function coverIconSource(kind, style) {
        var icon = Icons.coverDefinition(kind, style)
        return icon.native ? "image://theme/"+icon.native : Qt.resolvedUrl("pages/tube-icons/"+icon.artwork+"-light.png")
    }
    readonly property bool editorial: backend.uiCanvas === "editorial"
    readonly property color textInk: Theme.primaryColor
    readonly property color textMuted: Theme.secondaryColor
    readonly property var appearance: Logic.appearanceScales(backend.uiDensity, backend.uiText, backend.uiIcons)
    readonly property real textScale: appearance.text
    readonly property real iconScale: appearance.icons
    readonly property real densityScale: appearance.density
    readonly property real uiPaddingSmall: Theme.paddingSmall * densityScale
    readonly property real uiPaddingMedium: Theme.paddingMedium * densityScale
    readonly property real uiPaddingLarge: Theme.paddingLarge * densityScale
    readonly property real minimumTouchSize: Theme.itemSizeSmall
    readonly property real smallRowHeight: Math.max(minimumTouchSize, Theme.itemSizeSmall * densityScale)
    readonly property real iconActionSize: Math.max(smallRowHeight, Theme.iconSizeSmall * iconScale + 2 * uiPaddingSmall)
    readonly property var safeInsets: Logic.portraitSafeInsets(
        orientation === Orientation.Portrait || orientation === Orientation.PortraitInverted,
        orientation === Orientation.PortraitInverted,
        typeof Screen !== "undefined" ? Screen.height : height,
        typeof Screen !== "undefined" && Screen.hasCutouts && typeof Screen.topCutout !== "undefined" ? Screen.topCutout : null,
        typeof Screen !== "undefined" && Screen.hasCutouts && typeof Screen.bottomCutout !== "undefined" ? Screen.bottomCutout : null)
    readonly property real topSafeInset: safeInsets.top
    readonly property real bottomSafeInset: safeInsets.bottom
    Component.onCompleted: {
        if (typeof app.defaultPageCutoutMode !== "undefined")
            app.defaultPageCutoutMode = CutoutMode.AvoidLandscapeCutout
    }
    function surface(selected) { return editorial ? (selected ? blend(uiSurface,uiAccent,0.19) : uiSurface) : Theme.rgba(selected ? Theme.highlightColor : Theme.primaryColor,selected ? 0.20 : 0.08) }

    // Shared Python backend, reachable from any page as `app.backend`.
    property alias backend: backend
    // App-level "what's playing", reachable as `app.nowPlaying`.
    property alias nowPlaying: nowPlaying
    // The single, persistent GStreamer player. It lives here (not inside VideoPage) so audio keeps
    // playing when you leave the video page to browse elsewhere: VideoPage reparents it into its
    // video box while open and hands it back to playerHolder on close. Reachable as `app.gplayer`.
    property alias gplayer: gplayer
    // Audio-effects target for the Equalizer / volume-boost pages — always the singleton player
    // (its C++ setters are cheap no-ops until a pipeline is built).
    readonly property alias activePlayer: gplayer
    // True while gplayer plays in the background with no VideoPage attached — the app-level
    // controller (bgConn) then drives cover / lockscreen toggle+stop in the page's place.
    property bool bgAudioActive: false
    // The same QtMultimedia pipeline and output survive HLS and local-file navigation.
    property alias mediaPlayer: sharedMedia
    property alias mediaSurface: sharedOutput
    property string playbackKind: "gst" // gst, hls, local
    readonly property bool usingGst: playbackKind === "gst"
    readonly property bool playbackPlaying: usingGst ? gplayer.playing : sharedMedia.playbackState === MediaPlayer.PlayingState
    readonly property int playbackPosition: usingGst ? gplayer.position : sharedMedia.position
    readonly property int playbackDuration: usingGst ? gplayer.duration : sharedMedia.duration
    property Item videoOwner:playerHolder
    property bool videoAvailable:false
    property Item coverSurface:null
    property bool coverShowing:false
    readonly property bool coverVideoActive:!!playbackPresentation && playbackPresentation.coverActive
    function setPlaybackSurface(surface,hasVideo) {
        videoOwner=surface
        videoAvailable=hasVideo
        if(playbackPresentation)playbackPresentation.refresh()
    }
    function setCoverPresentation(surface,showing) {
        coverSurface=surface
        coverShowing=showing
    }

    function togglePlayback() {
        if (bgEnded) { resumeMiniPlayer(); return }
        if (usingGst) { if (gplayer.playing) gplayer.pause(); else gplayer.play() }
        else { if (playbackPlaying) sharedMedia.pause(); else sharedMedia.play() }
    }
    function backgroundFinished() {
        if (!bgAudioActive) return
        saveMiniPosition()
        nowPlaying.playing = false
        bgEnded = true
        if (backend.queueAutoplay && queueContinuation(nowPlaying.videoId,bgFromQueue) && !pageStack.busy && !backend.privateSession && Qt.application.active) {
            var next = Logic.nextQueueIndex(playQueue, playQueueIndex)
            if (next >= 0 && updateQueue(playQueue,next)) playItem(playQueue[next],true,false)
        }
    }
    property bool backgroundPrivate: false
    property bool bgFromQueue: false
    property bool bgEnded: false
    function parkMiniPlayer() {
        app.bgAudioActive=true
        app.setPlaybackSurface(miniSurface,playbackKind!=="local" || (lastVideo && lastVideo.kind!=="audio"))
    }
    function updateMiniVideo() { if(playbackPresentation)playbackPresentation.refresh() }
    function resumeMiniPlayer() {
        if (!bgAudioActive || !lastVideo || pageStack.busy) return
        var record = lastVideo
        var existing = pageStack.find(function(p){return p && p.videoId === record.id && p._played === true && (record.local ? p.localPlayback === true && p.path === record.path : p.infoOnly === false)})
        if (existing && !bgEnded) pageStack.pop(existing)
        else if (record.local) pageStack.push(Qt.resolvedUrl("pages/LocalPlayerPage.qml"), {videoId:record.id,title:record.title || "",path:record.path,kind:record.kind,fromQueue:bgFromQueue})
        else pageStack.push(Qt.resolvedUrl("pages/VideoPage.qml"), {videoId:record.id,title:record.title || "",fromQueue:bgFromQueue})
    }
    function saveMiniPosition() {
        if (bgAudioActive && !backgroundPrivate && !backend.privateSession && lastVideo && lastVideo.id && !lastVideo.local)
            backend.saveWatch(lastVideo.id, Math.floor(playbackPosition/1000), Math.floor(playbackDuration/1000), lastVideo.title, lastVideo.channel)
    }
    Timer { interval: 30000; repeat: true; running: app.bgAudioActive && app.playbackPlaying; onTriggered: app.saveMiniPosition() }
    // Last resolve()d info, kept so reopening the still-playing video repopulates its page
    // (description, comments, quality/caption menus) instantly — no re-resolve, no restart.
    property var lastResolvedInfo: null
    property string lastResolvedId: ""
    // The most recently left video, for quick-resume from the home page: {id, title, channel}.
    property var lastVideo: null
    // Autoplay queue for playlist playback: [{id,title}, …] + the index currently playing.
    property var playQueue: []
    property int playQueueIndex: -1
    property bool queueLoaded: false
    property string playNextAnchor: ""
    function queueContinuation(id, queued) { return isQueued(id) && (queued || playNextAnchor===id) }
    function playNext(video) {
        if (backend.privateSession || !queueLoaded) return
        var current=nowPlaying.active ? {id:nowPlaying.videoId,title:nowPlaying.title,uploader:nowPlaying.channel} : null
        if (current && !Logic.durableVideoId(current.id)) { showToast(qsTr("Cannot queue after this private link")); return }
        var next=Logic.insertNext(playQueue,current,video)
        if (!next || !updateQueue(next.items,next.index)) { showToast(qsTr("Cannot play this link next")); return }
        playNextAnchor=current ? current.id : ""
        if (bgAudioActive && current) bgFromQueue=true
        showToast(qsTr("Plays next"))
    }
    function openSheet(url, properties) {
        if (pageStack.busy) return
        sheetDispose.stop()
        sheetLoader.source = ""
        sheetLoader.setSource(url, properties || {})
        sheetLoader.visible = true
        if (sheetLoader.item) sheetLoader.item.forceActiveFocus()
    }
    function closeSheet() { if(sheetLoader.visible)Qt.inputMethod.hide(); sheetLoader.visible=false; sheetDispose.restart() }
    Loader { id:sheetLoader; anchors.fill:parent; z:1900; visible:false }
    Timer { id:sheetDispose; interval:1; onTriggered:if(!sheetLoader.visible)sheetLoader.source="" }
    Connections { target:pageStack; onCurrentPageChanged:app.closeSheet() }
    Connections { target:backend; onPrivateSessionChanged:app.closeSheet() }
    function collectionFilter(key) { app.openSheet(Qt.resolvedUrl("pages/TubeFilterSheet.qml"),{collection:key,initial:backend.collectionView(key)}) }
    function saveForLater(video) { backend.toggleWatchLater(video) }
    property var pendingPickerRows:[]
    property var pendingPickerOrigin:null
    function deferPlaylistPicker(rows) { pendingPickerRows=rows; pendingPickerOrigin=pageStack.currentPage; pickerTimer.restart() }
    Timer { id:pickerTimer; interval:20; onTriggered:{var rows=app.pendingPickerRows, origin=app.pendingPickerOrigin;app.pendingPickerRows=[];app.pendingPickerOrigin=null;if(pageStack.currentPage===origin)app.pickPlaylist(rows)} }
    function pickPlaylist(videos, callback) {
        if(backend.privateSession)return
        var rows=(videos || []).filter(function(v){return v && Logic.durableVideoId(v.id)})
        if(rows.length)app.openSheet(Qt.resolvedUrl("pages/TubePlaylistPickerSheet.qml"),{videos:rows,savedCallback:callback || null})
    }
    function openWatchLater() {
        for(var i=0;i<backend.playlists.length;i++)if(backend.playlists[i].role==="watch_later"){
            pageStack.push(Qt.resolvedUrl("pages/PlaylistPage.qml"),{playlistId:backend.playlists[i].id,playlistTitle:qsTr("Watch later")});return
        }
        app.showToast(qsTr("No saved videos"))
    }
    function playlistQuickAction(ref, action) {
        if(backend.privateSession || !ref || !/^[A-Za-z0-9_-]+$/.test(ref))return
        var origin=pageStack.currentPage
        if(action==="save") { backend.saveYoutubePlaylist(ref,function(r){app.showToast(r.ok ? qsTr("Playlist saved") : qsTr("Could not save playlist"))});return }
        app.showToast(qsTr("Loading playlist…"))
        backend.youtubePlaylist(ref,function(r){
            if(backend.privateSession || pageStack.currentPage!==origin)return
            if(!r.ok || !r.items || !r.items.length){app.showToast(qsTr("No videos loaded"));return}
            var rows=r.items.filter(function(v){return Logic.durableVideoId(v.id)})
            if(!rows.length)return
            if(action==="playlist")app.pickPlaylist(rows)
            else Remorse.popupAction(origin,qsTr("Queue %1 loaded videos for download").arg(rows.length),function(){if(!backend.privateSession)backend.bulkLibrary("video",rows,"")})
        })
    }
    function videoActions(video, queueIndex, privateItem) {
        app.openSheet(Qt.resolvedUrl("pages/TubeVideoActionsPage.qml"),{video:video,queueIndex:typeof queueIndex === "number" ? queueIndex : -1,privateItem:!!privateItem})
    }
    function openCreator(video) {
        if (!video.creator) return
        if (video.source === "youtube") pageStack.push(Qt.resolvedUrl("pages/ChannelPage.qml"),{channelRef:"https://www.youtube.com/channel/"+video.creator,channelId:video.creator,channelName:video.uploader,channelThumb:""})
        else pageStack.push(Qt.resolvedUrl("pages/TubeCreatorPage.qml"),{creator:{source:video.source,creator:video.creator,title:video.uploader,instance:video.instance || ""}})
    }
    function restoreQueue(state) {
        if (queueLoaded) return
        var clean = Logic.cleanQueue(state.items || [], typeof state.index === "number" ? state.index : -1)
        playQueue = clean.items; playQueueIndex = clean.index; queueLoaded = true
    }
    function updateQueue(items, index) {
        if (backend.privateSession || !queueLoaded) return false
        var clean = Logic.cleanQueue(items, index)
        playQueue = clean.items; playQueueIndex = clean.index
        backend.setSetting("playback_queue", clean)
        return true
    }
    function appendToQueue(video) {
        if (backend.privateSession) return false
        var rows = playQueue.slice()
        if (rows.some(function(r) { return r.id === video.id })) { showToast(qsTr("Already in queue")); return true }
        rows.push(video)
        var clean = Logic.cleanQueue(rows, playQueueIndex)
        if (clean.items.length <= playQueue.length || !updateQueue(clean.items, clean.index)) {
            showToast(qsTr("Could not save this link to the queue")); return false
        }
        showToast(qsTr("Added to playback queue")); return true
    }
    function addVideosToQueue(videos) {
        if (backend.privateSession || !queueLoaded) return false
        var rows = playQueue.slice()
        for (var i=0; i<videos.length; i++) rows.push(videos[i])
        var clean = Logic.cleanQueue(rows, playQueueIndex)
        if (!updateQueue(clean.items, clean.index)) return false
        var missing=videos.filter(function(v){return !clean.items.some(function(r){return r.id===v.id})}).length
        showToast(missing ? qsTr("Queue updated · %1 not added").arg(missing) : qsTr("Queue updated"))
        return missing===0
    }
    function playItem(video, queued, replace) {
        var local = Logic.downloadFor(backend.downloads, video.id)
        var dest = local ? Qt.resolvedUrl("pages/LocalPlayerPage.qml") : Qt.resolvedUrl("pages/VideoPage.qml")
        var props = local ? {title:local.title, path:local.path, kind:local.kind, videoId:video.id, fromQueue:queued}
                          : {videoId:video.id,title:video.title || "",fromQueue:queued,sourceRecord:video}
        if (queued) playNextAnchor=""
        if (replace) pageStack.replace(dest, props)
        else pageStack.push(dest, props)
    }
    function editQueue(from, to, expectedId) {
        if (typeof expectedId === "string" && (!playQueue[from] || playQueue[from].id !== expectedId)) return false
        var state = Logic.editQueue(playQueue, playQueueIndex, from, to)
        return updateQueue(state.items, state.index)
    }
    function isQueued(id) {
        return !backend.privateSession && playQueueIndex >= 0 && playQueue[playQueueIndex] && playQueue[playQueueIndex].id === id
    }

    // Push the persisted equalizer + volume-boost settings onto the live player. The C++ setters
    // are cheap no-ops when the pipeline isn't built yet — the values persist and apply at its
    // next build — so this is safe to call any time.
    function applyAudioFx() {
        if (!activePlayer)
            return
        activePlayer.setEqEnabled(backend.eqEnabled)
        var b = backend.eqBands || []
        for (var i = 0; i < 10; i++)
            activePlayer.setEqBand(i, b[i] || 0)
        activePlayer.setBoost(backend.boostGain)
    }

    // Hand the singleton player back to its off-screen home (VideoPage calls this on close, since
    // playerHolder is a private id of this component). Does NOT stop playback — the caller decides
    // whether audio keeps going in the background or is stopped.
    function parkPlayer() { app.setPlaybackSurface(playerHolder,false) }

    // Fully tear down background audio: stop the pipeline and drop the now-playing claim (cover /
    // MPRIS clear). Used by the lockscreen/cover Stop AND the resume-bar ✕, so dismissing the bar
    // actually stops the audio instead of leaving it playing headless. Clearing bgAudioActive +
    // nowPlaying.videoId also makes VideoPage's reattach guard fail, so reopening the video does a
    // clean fresh resolve rather than adopting a dead pipeline.
    function stopBackgroundAudio() {
        app.saveMiniPosition()
        gplayer.stop()
        sharedMedia.stop()
        sharedMedia.source = ""
        app.parkPlayer()
        // Release the kept audio-only downloader + its s-*.dat temp file, which otherwise leak until
        // app exit. Component.onDestruction releases on a normal leave, but the cover/lockscreen Stop
        // and resume-bar ✕ route here instead — and nowPlaying.videoId is still set at this point. (M11)
        app.backend.releasePlayback(nowPlaying.videoId, [])
        nowPlaying.active = false
        nowPlaying.videoId = ""
        nowPlaying.playing = false
        app.bgAudioActive = false
        app.backgroundPrivate = false
        app.bgFromQueue = false
        app.bgEnded = false
        app.lastVideo = null
        app.lastResolvedInfo = null
        app.lastResolvedId = ""
    }

    // Re-apply live whenever a setting changes (e.g. from the Equalizer page or the boost slider).
    Connections {
        target: backend
        onPrivateSessionChanged: if (backend.privateSession && app.bgAudioActive) app.backgroundPrivate = true
        onEqEnabledChanged: app.applyAudioFx()
        onEqBandsChanged: app.applyAudioFx()
        onBoostGainChanged: app.applyAudioFx()
    }

    // Dispatch a More-page ACTION row (see MorePage.qml) — entries carry a string `action` key
    // (functions can't survive the var-array model), which MorePage routes here.
    function moreAction(key) {
        if (key === "import-newpipe") importNewpipe()
        else if (key === "youtube-import") importYoutubeAccount()
    }

    // An engine result as {ok, text} for a toast (Logic.resultMessage). Called through the captured
    // window from pyotherside callbacks, where this file's ids and imports may not resolve.
    function resultMessage(res) { return Logic.resultMessage(res) }

    function importYoutubeAccount() {
        if (app.backend.accountBusy) return
        if (!app.backend.youtubeLoggedIn) {
            app.showToast(qsTr("Sign in first: Settings → Accounts"))
            return
        }
        var win = app
        win.showToast(qsTr("Importing from YouTube…"))
        win.backend.importYoutubeAccount(function(res) {
            var m = win.resultMessage(res)
            win.showToast(m.text || (m.ok ? qsTr("Imported from YouTube") : qsTr("Import failed")))
        })
    }

    // --- NewPipe / PipePipe subscription import (Home → More → "Import subscriptions") ---
    // Opens a file picker; the chosen .zip/newpipe.db is parsed by the engine and its YouTube
    // channel subscriptions merged in. A brief toast reports the result.
    function importNewpipe() {
        pageStack.push(newpipePicker)
    }
    Component {
        id: newpipePicker
        FilePickerPage {
            title: qsTr("Choose a NewPipe / PipePipe backup")
            nameFilters: [ "*.zip", "*.db" ]
            onSelectedContentPropertiesChanged: {
                // Capture the ApplicationWindow as a plain JS reference: the pyotherside callback
                // below is invoked from Backend's QML context (QJSValue.call), where the `app` ID
                // won't resolve — but a captured object reference the closure holds still works.
                var win = app
                win.showToast(qsTr("Importing…"))
                win.backend.importNewpipe(selectedContentProperties.filePath, function(res) {
                    var m = win.resultMessage(res)
                    win.showToast(m.text || (m.ok ? qsTr("Imported %n channel(s)", "", res.added)
                                                  : qsTr("Import failed")))
                })
            }
        }
    }

    // Transient status toast (used by the import; reusable for any brief app-wide feedback).
    property string toastText: ""
    function showToast(msg) { app.toastText = msg || ""; toastTimer.restart() }
    Timer { id: toastTimer; interval: 3000; onTriggered: app.toastText = "" }

    readonly property string activeSection: pageStack.currentPage && pageStack.currentPage.tubeSection ? pageStack.currentPage.tubeSection : ""
    readonly property real browseBottom: (navigation.visible ? navigation.height : 0) + (resumeBar.visible ? resumeBar.height : 0)
    readonly property real miniPlayerInset: resumeBar.visible ? resumeBar.height + app.bottomSafeInset : 0
    function navigateTo(target, searchKind) {
        if (pageStack.busy) return
        var home = pageStack.find(function(p) { return p && p.tubeHome === true })
        if (target === "home") {
            if (home) {
                home.tubeSection = target
                if (pageStack.currentPage !== home) pageStack.pop(home)
            }
            return
        }
        var focusSearch = target === "search" && app.activeSection === "home"
        var existing = pageStack.find(function(p) { return p && p.tubeRoot === true && p.tubeSection === target })
        if (existing) {
            if (target === "search" && searchKind) existing.chooseKind(searchKind)
            if (focusSearch) existing.focusSearchOnActivation = true
            if (pageStack.currentPage !== existing) pageStack.pop(existing)
        } else {
            pageStack.push(Qt.resolvedUrl(target === "search" ? "pages/SearchPage.qml" : target === "subscriptions" ? "pages/SubscriptionsPage.qml" : "pages/TubeLibraryPage.qml"),
                           target === "search" ? {requestedKind: searchKind || "", focusSearchOnActivation: focusSearch} : {})
        }
    }
    TubeNavigation {
        id: navigation
        z: 1001
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        section: app.activeSection === "subscriptions" ? "library" : app.activeSection
        visible: section.length > 0 && !Qt.inputMethod.visible
    }

    initialPage: Component { HomePage { } }

    // Inline so the cover shares this document's scope and can bind to `nowPlaying`
    // (a separate CoverPage.qml file can't reach an id declared here).
    cover: Component {
        CoverPage {
            active: nowPlaying.active
            title: nowPlaying.title
            channel: nowPlaying.channel
            playing: nowPlaying.playing
            hasVideo:app.videoAvailable
            onPresentationChanged:app.setCoverPresentation(surface,showing)
            onToggle: nowPlaying.toggleRequested()
            onStop:nowPlaying.stopRequested()
        }
    }

    allowedOrientations: defaultAllowedOrientations

    // The active video page keeps this in sync; the cover + MPRIS read it. stopRequested lets a
    // newly-started source tell the previous one to stop, so only one thing ever plays at a time.
    QtObject {
        id: nowPlaying
        property bool active: false
        property string videoId: ""      // the gplayer video currently loaded ("" = none/other source)
        property string title: ""
        property string channel: ""
        property bool playing: false
        signal toggleRequested()
        signal stopRequested()
    }

    property alias accountVault: vault
    property alias youtubeWebLogin: webLogin
    property bool rememberNewYoutubeSession: true
    property bool startupRestoreTried: false
    property bool quietVaultRestore: false
    property string vaultMessage: ""
    property bool signOutFlagSaved: true
    property string youtubeLoginMessage: ""
    function startYoutubeWebLogin(remember) {
        if (!backend.pyReady || !backend.settingsLoaded || backend.privateSession || backend.accountBusy || vaultBusy || webLogin.busy || backend.youtubeSessionPresent || backend.rememberedSession) return
        rememberNewYoutubeSession = !!remember
        youtubeLoginMessage = qsTr("Opening sign-in…")
        backend.accountBusy = true
        webLogin.start(backend.webBlockThirdParty,backend.webTrackingProtection,backend.webDoNotTrack)
    }
    YoutubeWebLogin {
        id: webLogin
        onFailed: {
            backend.accountBusy = false
            app.rememberNewYoutubeSession = false
            app.youtubeLoginMessage = message
            app.showToast(message)
        }
        onProfileReady: {
            app.activate()
            app.youtubeLoginMessage = qsTr("Checking account…")
            backend.connectWebProfile(profilePath, function(res) {
                webLogin.releaseProfile()
                if (res && res.ok) {
                    app.youtubeLoginMessage = ""
                    app.showToast(qsTr("YouTube connected"))
                    if (app.rememberNewYoutubeSession) app.rememberAccount()
                } else {
                    app.youtubeLoginMessage = res && res.error || qsTr("Could not connect YouTube")
                    app.showToast(app.youtubeLoginMessage)
                }
                app.rememberNewYoutubeSession = false
            })
        }
    }
    property bool vaultPreparing: false
    property bool vaultNeedsCleanup: false
    readonly property bool vaultBusy: vault.busy || vaultPreparing
    function rememberAccount() {
        if (vaultBusy || backend.accountBusy || backend.privateSession || !backend.settingsLoaded || !backend.youtubeLoggedIn) return
        vaultPreparing = true
        backend.sessionForVault(function(session) {
            app.vaultPreparing = false
            if (backend.privateSession || !backend.youtubeLoggedIn || !session.length) { app.showToast(qsTr("No active session")); return }
            vault.store(session, backend.savedSessionSlot)
        })
    }
    function unlockAccount() {
        if (!vaultBusy && !backend.privateSession && !backend.accountBusy && backend.rememberedSession && !backend.savedSessionBlocked) {
            quietVaultRestore = false
            backend.accountBusy = true
            vaultMessage = qsTr("Unlocking…")
            vault.restore(backend.savedSessionSlot)
        }
    }
    function tryStartupRestore() {
        if (startupRestoreTried || !backend.settingsLoaded || !backend.pyReady || !Qt.application.active) return
        if (vaultBusy || backend.accountBusy) return
        startupRestoreTried = true
        if (!backend.rememberedSession || backend.savedSessionBlocked || backend.privateSession || backend.youtubeSessionPresent) return
        quietVaultRestore = true
        backend.accountBusy = true
        vaultMessage = qsTr("Restoring session…")
        vault.restoreQuietly(backend.savedSessionSlot)
    }
    // Once per launch, after preferences load. Never summon an authentication prompt automatically.
    Timer { interval: 500; running: !app.startupRestoreTried && backend.settingsLoaded && Qt.application.active; repeat: true; onTriggered: app.tryStartupRestore() }
    function forgetAccount() {
        if (vaultBusy || backend.accountBusy) return
        // Suppress automatic restoration before clearing the active session. If deletion
        // fails, the next launch must not silently sign the user back in.
        var logout = function() {
            backend.youtubeLogout(function() {
                app.vaultMessage = ""
                app.showToast(qsTr("Signed out"))
                if (backend.rememberedSession || app.vaultNeedsCleanup) vault.forget()
            })
        }
        signOutFlagSaved = true
        if (backend.rememberedSession) {
            vaultPreparing = true
            backend.blockSavedSession(true, function(ok){app.signOutFlagSaved=ok;app.vaultPreparing=false;logout()})
        } else logout()
    }
    SessionVault {
        id: vault
        onWaiting: app.vaultMessage = app.quietVaultRestore ? qsTr("Secure storage is not responding") : qsTr("Waiting for device authentication")
        onCompleted: {
            var restoring = operation === "restore" || operation === "restoreQuietly"
            app.quietVaultRestore = false
            if (restoring) {
                if (!ok || !session.length || backend.privateSession || backend.savedSessionBlocked) {
                    backend.accountBusy = false
                    app.vaultMessage = qsTr("Session unavailable (%1). Tap Unlock.").arg(vault.lastError)
                    return
                }
                app.vaultPreparing = true
                backend.restoreVaultSession(session, function(res) {
                    app.vaultPreparing = false
                    backend.accountBusy = false
                    if (backend.privateSession) backend.setPrivateSession(true)
                    app.vaultMessage = res.ok ? "" : qsTr("Could not verify saved session. Retry or sign out.")
                })
                return
            }
            if (!ok) {
                if (operation === "forget") {
                    app.vaultMessage = app.signOutFlagSaved ? qsTr("Saved session not removed. Retry.") : qsTr("Sign-out not saved. Remove session before restarting.")
                } else if (vault.lastError === 22) {
                    app.vaultMessage = qsTr("Secure storage is locked. Unlock your phone and retry.")
                } else {
                    app.vaultMessage = qsTr("Session not saved (%1). Retry.").arg(vault.lastError)
                }
                app.showToast(app.vaultMessage)
                return
            }
            app.vaultMessage = ""
            if (operation === "store" || operation === "forget") {
                var stored=operation === "store"
                app.vaultNeedsCleanup = stored
                app.vaultPreparing=true
                backend.rememberVault(stored, slot, function(ok){
                    if (ok) app.vaultNeedsCleanup = false
                    app.vaultPreparing=false
                    app.vaultMessage=ok ? "" : qsTr("Could not save account preferences. Retry.")
                    app.showToast(ok ? (stored ? qsTr("Session saved securely") : qsTr("Saved session removed")) : app.vaultMessage)
                })
            }
        }
    }

    Backend { id: backend; onToastRequested: app.showToast(message); onPlaybackQueueRestored: app.restoreQueue(state) }

    // Off-screen home for the singleton player when no VideoPage is showing it (audio keeps
    // playing here; the video branch is frozen). VideoPage reparents gplayer into its video box.
    Item { id: playerHolder; visible: false; width: 0; height: 0 }

    MediaPlayer {
        id: sharedMedia
        autoPlay: false
        onPlaybackStateChanged: if (app.bgAudioActive && !app.usingGst) nowPlaying.playing = app.playbackPlaying
        onStatusChanged: if (status === MediaPlayer.EndOfMedia && !app.usingGst) app.backgroundFinished()
        onError: if (app.bgAudioActive && !app.usingGst) { app.bgEnded = true; nowPlaying.playing = false; app.showToast(qsTr("Playback interrupted")) }
    }
    VideoOutput {
        id: sharedOutput
        parent: playerHolder
        anchors.fill: parent
        source: sharedMedia
        fillMode: VideoOutput.PreserveAspectFit
        visible: false
    }
    VideoPlayer {
        id: gplayer
        parent: playerHolder
        anchors.fill: parent
        visible: false
        // Set before playback so the player picks its FBO render target + pipeline branch.
        hwDecode: backend.hwDecode
    }

    PlaybackPresentation {
        id:playbackPresentation
        gstItem:gplayer
        mediaItem:sharedOutput
        ownerSurface:app.videoOwner
        coverSurface:app.coverSurface
        foreground:Qt.application.active
        coverVisible:app.coverShowing
        hasPlayback:nowPlaying.active
        hasVideo:app.videoAvailable
        usingGst:app.usingGst
    }

    // Background controller: while gplayer plays with no VideoPage attached (bgAudioActive), the
    // page's own nowPlaying handler is gone, so the app drives cover / lockscreen toggle + stop.
    Connections {
        target: app.bgAudioActive ? nowPlaying : null
        onToggleRequested: app.togglePlayback()
        onStopRequested: app.stopBackgroundAudio()
    }
    // Keep the cover / lockscreen play-state honest while backgrounded (a page in front does its
    // own sync). If the backgrounded track ends, reflect the stop but leave the cover claimed.
    Connections {
        target: gplayer
        onPlayingChanged: if (app.bgAudioActive && app.usingGst) nowPlaying.playing = gplayer.playing
        onEnded: if (app.usingGst) app.backgroundFinished()
        // No page is attached to recover a background stall (a 403 etc.), so just reflect that it
        // stopped — reopening the video re-resolves and resumes from the saved position.
        onErrorOccurred: if (app.bgAudioActive && app.usingGst) {
            nowPlaying.playing = false
            app.bgEnded = true
            app.showToast(qsTr("Playback interrupted. Reopen the video to retry."))
        }
    }

    // Optional MPRIS (lockscreen) controls, isolated so a missing plugin degrades quietly.
    Loader {
        source: Qt.resolvedUrl("MprisControls.qml")
        onLoaded: item.np = nowPlaying
        onStatusChanged: if (status === Loader.Error)
            console.log("TubeFish: MPRIS unavailable (org.nemomobile.mpris not installed)")
    }

    // A link that arrived before the Python backend finished importing (cold D-Bus activation);
    // held here and flushed once backend.pyReady flips.
    property string pendingUrl: ""

    Connections {
        target: backend
        onPyReadyChanged: if (backend.pyReady && app.pendingUrl.length > 0) {
            var u = app.pendingUrl
            app.pendingUrl = ""
            app.routeUrl(u)
        }
    }

    // Stop the PO-token sidecar cleanly when the app quits. A kernel PDEATHSIG on the child
    // is the real guarantee (it fires even on a hard kill); this is the graceful path.
    Connections {
        target: Qt.application
        onAboutToQuit: backend.stopPotServer()
    }

    // Open incoming youtube.com / youtu.be links (from the browser or another app). The URL
    // dispatcher calls this D-Bus method (see the .desktop X-Maemo-Service); Python classifies
    // the link and we route to the right page. Videos + channels now; playlists land in Batch C.
    function routeUrl(url) {
        if (!url)
            return
        if (!backend.pyReady) {   // module still importing (cold launch) — buffer, flush on ready
            app.pendingUrl = url
            return
        }
        backend.parseUrl(url, function(res) {
            var r0 = Logic.routeFor(res)
            if (!r0) {
                app.backend.validateSource(url, function(v) {
                    if (v && v.ok) pageStack.push(Qt.resolvedUrl("pages/VideoPage.qml"), {videoId: v.url, title: ""})
                    else app.showToast((v && v.error) || qsTr("Unsupported link"))
                })
                return
            }
            if (r0.page === "video")
                pageStack.push(Qt.resolvedUrl("pages/VideoPage.qml"), { videoId: r0.id, title: "" })
            else if (r0.page === "channel")
                pageStack.push(Qt.resolvedUrl("pages/ChannelPage.qml"),
                    { channelRef: r0.ref, channelName: "", channelId: r0.id, channelThumb: "" })
            else if (r0.page === "playlist") {
                // Save the playlist into the library (async), then show the library — it fills in
                // once the fetch completes since the page binds to backend.playlists.
                backend.saveYoutubePlaylist(r0.ref, function(r) {
                    if (!r || !r.ok) app.showToast((r && r.error) ? r.error : qsTr("Couldn't save playlist"))
                })
                pageStack.push(Qt.resolvedUrl("pages/PlaylistsPage.qml"))
            }
        })
    }

    property string externalPending: ""
    property bool externalDialogOpen: false
    property string lastExternalUrl: ""
    property double lastExternalTime: 0
    property bool descriptionBrowserPending: false
    function openDescriptionUrl(url) {
        if (!Logic.descriptionWebUrl(url) || tubeLinkRouter.busy) return
        descriptionBrowserPending = tubeLinkRouter.openBrowser(url)
        if (!descriptionBrowserPending) showToast(qsTr("Could not open browser"))
    }
    Connections {
        target: tubeLinkRouter
        onBrowserOpened: {
            if (!app.descriptionBrowserPending) return
            app.descriptionBrowserPending = false
            if (!ok) app.showToast(qsTr("Could not open browser"))
        }
    }
    function openCopiedLink() {
        // Read the clipboard only on this explicit user action, never on app activation.
        var copied = String(Clipboard.text || "").trim()
        if (!/^https?:\/\//i.test(copied) || copied.length>4096) { showToast(qsTr("Copy a video link first")); return }
        requestExternalUrl(copied)
    }
    function requestExternalUrl(url) {
        if (typeof url !== "string" || !/^https?:\/\//i.test(url) || url.length > 4096) return
        if (externalDialogOpen || externalPending === url || (lastExternalUrl === url && Date.now()-lastExternalTime < 3000)) return
        lastExternalUrl = url; lastExternalTime = Date.now()
        externalPending = url
        externalLinkTimer.restart()
    }
    Timer {
        id: externalLinkTimer; interval: 150; repeat: true
        onTriggered: {
            if (!app.externalPending.length) { stop(); return }
            if (pageStack.busy || !backend.pyReady || !pageStack.currentPage) return
            stop()
            var url = app.externalPending
            app.externalPending = ""
            app.externalDialogOpen = true
            pageStack.push(openLinkDialog, {incomingUrl: url})
        }
    }
    Component {
        id: openLinkDialog
        Dialog {
            id: linkDialog
            property string incomingUrl: ""
            property bool openingBrowser: false
            canAccept: !openingBrowser
            Column {
                width: parent.width; spacing: Theme.paddingMedium
                DialogHeader { title: qsTr("Open in TubeFish?"); acceptText: qsTr("Open") }
                Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; text: qsTr("Open video or channel from %1?").arg((/^https?:\/\/([^\/?#@]+)(?:[\/?#]|$)/i.exec(linkDialog.incomingUrl) || ["",qsTr("shared link")])[1]); textFormat: Text.PlainText; color: Theme.secondaryColor; wrapMode: Text.Wrap }
                TubeButton {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: linkDialog.openingBrowser ? qsTr("Opening browser…") : qsTr("Open in Jolla Browser")
                    glyph: "link"
                    enabled: !tubeLinkRouter.busy
                    onClicked: {
                        linkDialog.openingBrowser = tubeLinkRouter.openBrowser(linkDialog.incomingUrl)
                        if (!linkDialog.openingBrowser) app.showToast(qsTr("Could not open browser"))
                    }
                }
            }
            Connections {
                target: tubeLinkRouter
                onBrowserOpened: {
                    if (!linkDialog.openingBrowser) return
                    linkDialog.openingBrowser = false
                    if (ok && pageStack.currentPage === linkDialog) pageStack.pop()
                    else if (!ok) app.showToast(qsTr("Could not open browser"))
                }
            }
            onAccepted: { app.pendingConfirmedUrl = incomingUrl; confirmedLinkTimer.restart() }
            Component.onDestruction: { app.externalDialogOpen = false }
        }
    }
    property string pendingConfirmedUrl: ""
    Timer {
        id: confirmedLinkTimer; interval: 150; repeat: true
        onTriggered: {
            if (pageStack.busy || app.externalDialogOpen) return
            stop()
            var u = app.pendingConfirmedUrl
            app.pendingConfirmedUrl = ""
            app.routeUrl(u)
        }
    }
    // A live miniature of the same GStreamer surface. No second decoder or stream request.
    Item {
        id: resumeBar
        z: 1000
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: navigation.visible ? navigation.height : app.bottomSafeInset }
        height: Math.max(Theme.itemSizeMedium + Theme.paddingSmall, Theme.fontSizeExtraSmall * app.textScale * 2.5 + 2 * Theme.paddingSmall)
        visible: app.bgAudioActive && app.lastVideo && !Qt.inputMethod.visible
                 && Logic.playbackDockAllowed(app.activeSection,
                    pageStack.currentPage && pageStack.currentPage.detachedPlayback === true,
                    pageStack.currentPage && pageStack.currentPage.hideDock === true)
        onVisibleChanged: app.updateMiniVideo()
        Rectangle { anchors.fill: parent; color: app.editorial ? app.uiSurface : Theme.overlayBackgroundColor }
        Rectangle {
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: Math.max(1, Theme.pixelRatio)
            color: app.editorial ? app.uiLine : Theme.rgba(Theme.primaryColor, 0.15)
        }
        BackgroundItem {
            anchors.fill: parent
            onClicked: app.resumeMiniPlayer()
        }
        Rectangle {
            id: miniFrame
            anchors { left: parent.left; leftMargin: Theme.paddingMedium; verticalCenter: parent.verticalCenter }
            height: parent.height - 2*Theme.paddingSmall; width: Math.round(height*16/9)
            color: "black"; radius: Theme.paddingSmall; clip: true
            Item { id: miniSurface; anchors.fill: parent }
            BackgroundItem { anchors.fill: parent; onClicked: app.resumeMiniPlayer() }
        }
        Label {
            anchors { left: miniFrame.right; leftMargin: Theme.paddingMedium; right: miniControls.left; rightMargin: Theme.paddingSmall; verticalCenter: parent.verticalCenter }
            text: app.lastVideo ? app.lastVideo.title : ""
            font.pixelSize: Theme.fontSizeExtraSmall * app.textScale; maximumLineCount: 2; wrapMode: Text.Wrap; elide: Text.ElideRight
            color: app.textInk; textFormat: Text.PlainText
        }
        Row {
            id: miniControls
            anchors { right: parent.right; rightMargin: Theme.paddingSmall; verticalCenter: parent.verticalCenter }
            Repeater {
                model: [app.playbackPlaying ? "pause" : "play", "close"]
                delegate: BackgroundItem {
                    width: Theme.itemSizeSmall; height: width
                    Accessible.name: index === 1 ? qsTr("Stop playback") : app.playbackPlaying ? qsTr("Pause") : qsTr("Play")
                    TubeNavIcon { anchors.centerIn: parent; kind: modelData; width: Math.min(Theme.iconSizeSmall * app.iconScale, parent.width * 0.65); ink: app.textInk }
                    onClicked: {
                        if (index === 1) app.stopBackgroundAudio()
                        else app.togglePlayback()
                    }
                }
            }
        }
        Rectangle {
            anchors { left: parent.left; bottom: parent.bottom }
            width: parent.width * Math.max(0, Math.min(1, app.playbackDuration > 0 ? app.playbackPosition/app.playbackDuration : 0))
            height: Math.max(2, Theme.pixelRatio*2); color: Theme.highlightColor
        }
    }

    // Transient toast banner — floats at the bottom, above the resume bar when it's showing.
    Rectangle {
        z: 2000
        visible: app.toastText.length > 0
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: app.browseBottom + Theme.paddingLarge
        }
        width: Math.min(app.width - 2 * Theme.horizontalPageMargin,
                        toastLabel.implicitWidth + 2 * Theme.paddingLarge)
        height: toastLabel.paintedHeight + 2 * Theme.paddingMedium
        radius: Theme.paddingMedium
        color: Theme.rgba(Theme.overlayBackgroundColor, 0.94)
        Label {
            id: toastLabel
            anchors.centerIn: parent
            width: Math.min(implicitWidth, app.width - 4 * Theme.horizontalPageMargin)
            text: app.toastText
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            color: Theme.primaryColor
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
