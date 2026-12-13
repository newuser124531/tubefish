import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Share 1.0
import "../logic.js" as Logic

TubeSheet {
    id: page
    originalArtwork: true
    title: video.title || qsTr("Video actions")
    onDismissed:app.closeSheet()
    property var video: ({})
    property int queueIndex: -1
    property bool privateItem: false
    property bool creatorLoading: false
    readonly property bool youtubeVideo: /^[A-Za-z0-9_-]{11}$/.test(video.id || "")
    readonly property bool hasCreator: youtubeVideo ? /^UC[A-Za-z0-9_-]{22}$/.test(video.creator || "") : !!video.creator
    readonly property bool canSave: !privateItem && !app.backend.privateSession && Logic.durableVideoId(video.id)
    readonly property bool canFollow: !privateItem && !app.backend.privateSession && hasCreator && !!video.uploader && ["youtube","peertube","dailymotion","archive"].indexOf(video.source)>=0
    function findCreator() {
        if (!youtubeVideo || (hasCreator && video.uploader)) return
        creatorLoading = true
        app.backend.videoInfo(video.id, function(res) {
            if (!page) return
            page.creatorLoading = false
            if (!res || !res.ok || !res.info) return
            var info = res.info, v = {}, key
            for (key in page.video) v[key] = page.video[key]
            v.source = "youtube"
            v.creator = /^UC[A-Za-z0-9_-]{22}$/.test(info.channel_id || "") ? info.channel_id : (/^UC[A-Za-z0-9_-]{22}$/.test(v.creator || "") ? v.creator : "")
            v.uploader = info.uploader || info.channel || v.uploader || ""
            page.video = v
        })
    }
    Component.onCompleted: findCreator()
    readonly property string shareUrl: /^[A-Za-z0-9_-]{11}$/.test(video.id || "") ? "https://www.youtube.com/watch?v="+video.id : (video.id || "")
    readonly property bool subscribed: app.backend.isFollowing(video.source,video.creator,video.instance || "")
    ShareAction { id: share; mimeType:"text/x-url"; title:qsTr("Share link") }
    function finish(action) {
        // Capture the record before leaving this page. Do not act on a recycled list delegate.
        var v=video, address=shareUrl
        if (action === "share") { share.resources=[{type:"text/x-url",linkTitle:v.title,status:address}]; share.trigger(); return }
        if (action === "save") { app.saveForLater(v); app.closeSheet(); return }
        if (action === "playlistAdd") { app.closeSheet(); app.deferPlaylistPicker([v]); return }
        if (action === "queue") { app.closeSheet(); pageStack.push(Qt.resolvedUrl("TubePlayQueuePage.qml")); return }
        if (action === "creator") { app.closeSheet(); app.openCreator(v); return }
        if (action === "channelPlaylists") {
            app.closeSheet()
            pageStack.push(Qt.resolvedUrl("ChannelPlaylistsPage.qml"),{channelRef:v.creator,channelName:v.uploader}); return
        }
        if (action === "playlist") {
            app.closeSheet()
            if (v.returnToPlaylist) {
                if (pageStack.currentPage && pageStack.currentPage.videoId === v.id) pageStack.pop()
                return
            }
            else if (v.playlistRef) pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"), {ytRef:v.playlistRef,playlistTitle:v.playlistTitle || ""})
            else if (v.localPlaylist) pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"), {playlistId:v.localPlaylist,playlistTitle:v.playlistTitle || ""})
            return
        }
        if (action === "removePlaylist") {
            var origin=pageStack.currentPage
            app.closeSheet()
            Remorse.popupAction(origin,qsTr("Removing video"),function(){
                if(app.backend.privateSession) return
                app.backend.removeFromPlaylist(v.localPlaylist,v.id,function(result){
                    if (!result) { app.showToast(qsTr("Could not remove video")); return }
                    if (typeof v.refreshPlaylist === "function") v.refreshPlaylist()
                })
            }); return
        }
        if (action === "details") {
            app.closeSheet()
            pageStack.push(Qt.resolvedUrl("VideoPage.qml"),{videoId:v.id,title:v.title,infoOnly:true,infoThumbnail:v.thumbnail || ""}); return
        }
        if (action === "watched") {
            var e=app.backend.watchMap ? app.backend.watchMap[v.id] : undefined
            app.backend.setWatched(v.id,!(e && e.w),v.title,v.uploader || ""); app.closeSheet(); return
        }
        if (action === "subscribe") { app.backend.toggleCreator(v.source,v.creator,v.uploader,v.instance || "","",""); return }
        if (action === "open") { Qt.openUrlExternally(address); return }
        if (action === "copy") { Clipboard.text=address; app.showToast(qsTr("Link copied")) }
        else if (action === "append") app.appendToQueue(v)
        else if (action === "next") app.playNext(v)
        else if (action === "download") app.backend.download(v.id,v.title,"video")
        else if (action === "audio") app.backend.download(v.id,v.title,"audio")
        else if (action === "remove") {
            for (var i=0;i<app.playQueue.length;i++) if (app.playQueue[i].id===v.id) { app.editQueue(i,-1); break }
        }
        app.closeSheet()
    }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"save"; title:qsTr("Save to Watch later"); enabled:page.canSave; onClicked:page.finish("save") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"playlist"; title:qsTr("Add to playlist"); enabled:page.canSave; onClicked:page.finish("playlistAdd") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"download"; title:qsTr("Download"); enabled:page.canSave; onClicked:page.finish("download") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"audio"; title:qsTr("Download audio"); enabled:page.canSave; onClicked:page.finish("audio") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"share"; title:qsTr("Share"); enabled:true; onClicked:page.finish("share") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"addqueue"; title:qsTr("Add to queue"); enabled:page.canSave && app.queueLoaded; onClicked:page.finish("append") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"next"; title:qsTr("Play next"); enabled:page.canSave && app.queueLoaded && (!app.nowPlaying.active || app.nowPlaying.videoId!==page.video.id); onClicked:page.finish("next") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"queue"; title:qsTr("Playback queue"); enabled:true; onClicked:page.finish("queue") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"copy"; title:qsTr("Copy link"); enabled:true; onClicked:page.finish("copy") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; originalArtwork:page.originalArtwork; glyph:"external"; title:qsTr("Open link"); enabled:true; onClicked:page.finish("open") }
    TubeActionRow {
                x:Theme.horizontalPageMargin; width:parent.width-2*x
                visible:page.canFollow
                flat:true; originalArtwork:page.originalArtwork; glyph:page.subscribed ? "check" : "subscribe"; title:page.subscribed ? qsTr("Unfollow") : qsTr("Follow")
                subtitle:video.uploader || ""; onClicked:page.finish("subscribe")
            }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:page.youtubeVideo || !!video.creator; enabled:page.hasCreator && !page.creatorLoading; flat:true; originalArtwork:page.originalArtwork; glyph:"channels"; title:qsTr("View channel"); subtitle:page.creatorLoading ? qsTr("Loading…") : ""; onClicked:page.finish("creator") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:page.hasCreator && page.youtubeVideo; flat:true; originalArtwork:page.originalArtwork; glyph:"queue"; title:qsTr("Channel playlists"); onClicked:page.finish("channelPlaylists") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:!!video.playlistRef || !!video.localPlaylist; flat:true; originalArtwork:page.originalArtwork; glyph:"queue"; title:video.returnToPlaylist ? qsTr("Back to playlist") : qsTr("View playlist"); subtitle:video.playlistTitle || ""; onClicked:page.finish("playlist") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:page.youtubeVideo; flat:true; originalArtwork:page.originalArtwork; glyph:"external"; title:qsTr("Video details"); onClicked:page.finish("details") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:page.canSave; flat:true; originalArtwork:page.originalArtwork; glyph:"check"; title:(app.backend.watchMap && app.backend.watchMap[video.id] && app.backend.watchMap[video.id].w) ? qsTr("Mark as unwatched") : qsTr("Mark as watched"); onClicked:page.finish("watched") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:!!video.localPlaylist && !!video.canRemoveFromPlaylist && page.canSave; flat:true; originalArtwork:page.originalArtwork; glyph:"delete"; title:qsTr("Remove from playlist"); onClicked:page.finish("removePlaylist") }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:page.queueIndex>=0; enabled:!app.backend.privateSession; flat:true; originalArtwork:page.originalArtwork; glyph:"delete"; title:qsTr("Remove from queue"); onClicked:page.finish("remove") }
}
