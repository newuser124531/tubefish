// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/LocalPlayerPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import "../logic.js" as Logic

// Plays a downloaded local file (muxed mp4 or m4a) with QtMultimedia — no yt-dlp, no proxy,
// since the file is a plain container. Reuses TransportControls and the now-playing/cover
// plumbing so downloaded audio still works on the cover + lockscreen.
TubePage {
    id: page
    allowedOrientations: Orientation.All

    readonly property bool localPlayback: true
    property bool _played: false
    readonly property var mediaPlayer: app.mediaPlayer
    readonly property bool ownsPlayer: app.videoOwner === videoSurface
    property string title: ""
    property string videoId: ""
    property bool fromQueue: false
    property string path: ""        // local file path
    property string kind: "video"   // "audio" | "video"
    property string errorText: ""

    property bool landscape: page.orientation === Orientation.Landscape
                             || page.orientation === Orientation.LandscapeInverted
    property bool controlsShown: true

    // Portrait-only drop below the physical camera cutout (OS geometry), matching the online player.
    // Guarded — Screen.hasCutouts / Screen.topCutout only exist on newer Silica.
    property real notchOffset: (typeof Screen !== "undefined" && Screen.hasCutouts && Screen.topCutout)
                               ? (Screen.topCutout.y + Screen.topCutout.height)
                               : 0

    property int positionMs: mediaPlayer.position
    property int durationMs: mediaPlayer.duration
    property bool isPlaying: mediaPlayer.playbackState === MediaPlayer.PlayingState

    function togglePlay() {
        if (mediaPlayer.playbackState === MediaPlayer.PlayingState)
            mediaPlayer.pause()
        else
            mediaPlayer.play()
    }
    function toggleFullscreen() {
        page.allowedOrientations = page.landscape ? Orientation.Portrait : Orientation.Landscape
    }

    Connections {
        target: mediaPlayer
        onError: if (page.ownsPlayer) page.errorText = mediaPlayer.errorString
        onStatusChanged: if (page.ownsPlayer && mediaPlayer.status === MediaPlayer.EndOfMedia && page.status === PageStatus.Active && app.backend.queueAutoplay && app.queueContinuation(page.videoId,page.fromQueue)) {
            var ni = Logic.nextQueueIndex(app.playQueue, app.playQueueIndex)
            if (ni >= 0 && app.updateQueue(app.playQueue,ni)) app.playItem(app.playQueue[ni], true, true)
        }
    }

    // Now-playing (cover + MPRIS), same as the online player.
    function claimNowPlaying() {
        app.bgAudioActive = false
        app.bgEnded = false
        app.nowPlaying.videoId = page.videoId
        app.nowPlaying.title = page.title
        app.nowPlaying.channel = qsTr("Downloaded")
        app.nowPlaying.playing = page.isPlaying
        app.nowPlaying.active = true
        nowPlayingConn.target = app.nowPlaying
    }
    Connections {
        id: nowPlayingConn
        target: null
        onToggleRequested: page.togglePlay()
        onStopRequested: { if (page.ownsPlayer) { mediaPlayer.stop(); mediaPlayer.source = ""; app.parkPlayer() }; nowPlayingConn.target = null; app.nowPlaying.active = false; app.nowPlaying.videoId = "" }
    }
    onIsPlayingChanged: {
        if (!page.isPlaying)
            page.controlsShown = true
        if (nowPlayingConn.target)
            app.nowPlaying.playing = page.isPlaying
    }

    function attach() {
        var adopt = app.bgAudioActive && !app.bgEnded && app.playbackKind === "local" && app.lastVideo && app.lastVideo.path === page.path
        if (!adopt) {
            app.nowPlaying.stopRequested()
            app.gplayer.stop()
            mediaPlayer.stop()
            mediaPlayer.source = ""
        }
        app.playbackKind = "local"
        app.setPlaybackSurface(videoSurface, page.kind === "video")
        app.lastVideo = null
        page.claimNowPlaying()
        page._played = true
        if (!adopt && page.path) { mediaPlayer.source = "file://" + page.path; mediaPlayer.play() }
    }
    function park() {
        if (!page.ownsPlayer || !page._played) return false
        if (!page.isPlaying && page.positionMs <= 0) return false
        app.lastVideo = {id:page.videoId, title:page.title, channel:qsTr("Downloaded"), local:true, path:page.path, kind:page.kind}
        app.backgroundPrivate = app.backend.privateSession
        app.bgFromQueue = app.queueContinuation(page.videoId,page.fromQueue)
        nowPlayingConn.target = null
        app.parkMiniPlayer()
        return true
    }
    Component.onCompleted: attach()
    onStatusChanged: {
        if (status === PageStatus.Inactive) park()
        if (status === PageStatus.Active && page._played && !page.ownsPlayer && app.bgAudioActive && app.lastVideo && app.lastVideo.path === page.path && !app.bgEnded) attach()
    }
    Component.onDestruction: {
        if (!page.ownsPlayer || park()) return
        nowPlayingConn.target = null
        mediaPlayer.stop()
        mediaPlayer.source = ""
        app.parkPlayer()
        app.nowPlaying.active = false
        app.nowPlaying.videoId = ""
    }

    // Notch spacer (portrait only): a black strip so the camera cutout sits over black, with the
    // video dropped below it rather than clipped.
    Rectangle {
        visible: !page.landscape && page.notchOffset > 0
        color: "black"
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: page.notchOffset
    }

    Rectangle {
        id: videoBox
        color: "black"
        anchors { top: parent.top; left: parent.left; right: parent.right
                  topMargin: page.landscape ? 0 : page.notchOffset }
        height: page.landscape ? page.height : Math.round(width * 9 / 16)

        Item { id: videoSurface; anchors.fill: parent }
        Label {   // audio: show the title in the black box
            anchors.centerIn: parent
            visible: page.kind === "audio" && page.errorText.length === 0
            width: parent.width - 2 * Theme.paddingLarge
            text: page.title
            color: "white"
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.fontSizeMedium * app.textScale
        }
        Label {
            anchors.centerIn: parent
            visible: page.errorText.length > 0
            width: parent.width - 2 * Theme.paddingLarge
            text: page.errorText
            color: Theme.errorColor
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: page.controlsShown = !page.controlsShown
        }
        TransportControls {
            anchors.fill: parent
            enabled: page.controlsShown
            opacity: page.controlsShown ? 1 : 0
            Behavior on opacity { FadeAnimation {} }
            positionMs: page.positionMs
            durationMs: page.durationMs
            isPlaying: page.isPlaying
            speedEnabled: false
            fullscreen: page.landscape
            onSeekRequested: mediaPlayer.seek(ms)
            onTogglePlay: page.togglePlay()
            onToggleFullscreen: page.toggleFullscreen()
            onInteracted: page.controlsShown = true
        }
    }
    Timer {
        interval: 3500
        running: page.controlsShown && page.isPlaying
        onTriggered: page.controlsShown = false
    }

    // Keep the display awake while a downloaded VIDEO visibly plays, same as VideoPage.
    // Downloaded audio is excluded: there is nothing to watch, and blanking doesn't stop the sound.
    KeepAwake {
        playing: page.isPlaying && page.kind !== "audio"
        onScreen: page.status === PageStatus.Active
        positionMs: page.positionMs
    }

    SilicaFlickable {
        visible: !page.landscape
        anchors {
            top: videoBox.bottom; bottom: parent.bottom
            left: parent.left; right: parent.right
        }
        contentHeight: col.height
        Column {
            id: col
            width: parent.width
            TubeHeader { title: page.title }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                text: page.kind === "audio" ? qsTr("Downloaded audio") : qsTr("Downloaded video")
                font.pixelSize: Theme.fontSizeSmall * app.textScale
                color: Theme.secondaryColor
            }
        }
    }
}
