import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

TubePage {
    id: page
    property bool hideDock: true
    allowedOrientations: Orientation.All
    property var records: []
    property string mode: "videos"
    property string playlistId: ""
    property var selection: null
    property bool busy: false
    readonly property bool videoActions: ["videos","playlist","history","downloads","queue"].indexOf(mode)>=0
    readonly property bool canDownload: videoActions && mode!=="downloads"
    readonly property var videos: records.filter(function(r){return Logic.durableVideoId(r.id)})
    function finish(result) {
        if (!page) return
        page.busy=false
        if (result && result.ok && selection) {
            selection.clear()
            if (typeof selection.refresh === "function") selection.refresh()
        }
        if (result && result.ok && pageStack.currentPage === page) pageStack.pop()
    }
    function run(action, confirm) {
        if (busy || app.backend.privateSession || !records.length) return
        var snapshot=records.slice(), target=playlistId
        var apply=function(){
            if (!page || app.backend.privateSession) return
            page.busy=true
            if (action === "delete_downloads") {
                for (var i=0;i<snapshot.length;i++) if (app.playbackKind === "local" && app.nowPlaying.active && app.nowPlaying.videoId === snapshot[i].id) app.nowPlaying.stopRequested()
            }
            if (action === "remove_queue") {
                var state=Logic.removeQueueSelection(app.playQueue,app.playQueueIndex,Logic.selectionKeys(snapshot,"queue"))
                page.finish({ok:app.updateQueue(state.items,state.index)})
            } else app.backend.bulkLibrary(action,snapshot,target,function(result){if(page)page.finish(result)})
        }
        if (confirm) Remorse.popupAction(page,qsTr("Updating %1 selected items").arg(snapshot.length),apply)
        else apply()
    }
    SilicaFlickable {
        anchors.fill:parent
        contentHeight:body.height+Theme.paddingLarge
        Column {
            id:body; width:parent.width; spacing:Theme.paddingSmall
            TubeHeader { title:qsTr("%1 selected").arg(page.records.length) }
            Column {
                x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall
                enabled:!page.busy && !app.backend.privateSession
                Grid {
                    width:parent.width; columns:2; spacing:Theme.paddingSmall
                    visible:page.videoActions
                    TubeIconAction { width:(parent.width-parent.spacing)/2; height:Theme.itemSizeLarge; glyph:"add-playlist"; label:qsTr("Add to playlist"); enabled:page.videos.length>0; onClicked:pageStack.push(Qt.resolvedUrl("AddToPlaylistPage.qml"),{videos:page.videos,savedCallback:function(){if(page && page.selection)page.selection.clear()}}) }
                    TubeIconAction { width:(parent.width-parent.spacing)/2; height:Theme.itemSizeLarge; glyph:"add-queue"; label:qsTr("Add to queue"); enabled:page.mode!=="queue" && page.videos.length>0 && app.queueLoaded; onClicked:if(app.addVideosToQueue(page.videos))page.finish({ok:true}) }
                    TubeIconAction { width:(parent.width-parent.spacing)/2; height:Theme.itemSizeLarge; glyph:"download"; label:qsTr("Download videos"); visible:page.canDownload; enabled:page.videos.length>0; onClicked:page.run("video",false) }
                    TubeIconAction { width:(parent.width-parent.spacing)/2; height:Theme.itemSizeLarge; glyph:"download-audio"; label:qsTr("Download audio"); visible:page.canDownload; enabled:page.videos.length>0; onClicked:page.run("audio",false) }
                    TubeIconAction { width:(parent.width-parent.spacing)/2; height:Theme.itemSizeLarge; glyph:"watched"; label:qsTr("Mark watched"); onClicked:page.run("watched",false) }
                    TubeIconAction { width:(parent.width-parent.spacing)/2; height:Theme.itemSizeLarge; glyph:"watched"; active:true; label:qsTr("Mark unwatched"); onClicked:page.run("unwatched",false) }
                }
                TubeActionRow { width:parent.width; glyph:"remove"; title:qsTr("Remove from playlist"); visible:page.mode==="playlist" && !!page.playlistId; onClicked:page.run("remove_playlist",true) }
                TubeActionRow { width:parent.width; glyph:"delete"; title:qsTr("Delete playlists"); subtitle:qsTr("Local library only"); visible:page.mode==="playlists"; onClicked:page.run("delete_playlists",true) }
                TubeActionRow { width:parent.width; glyph:"unfollow"; title:qsTr("Unfollow"); subtitle:qsTr("On this device"); visible:page.mode==="following"; onClicked:page.run("unsubscribe",true) }
                TubeActionRow { width:parent.width; glyph:"delete"; title:qsTr("Delete downloads"); visible:page.mode==="downloads"; onClicked:page.run("delete_downloads",true) }
                TubeActionRow { width:parent.width; glyph:"remove"; title:qsTr("Remove from queue"); visible:page.mode==="queue"; onClicked:page.run("remove_queue",true) }
                TubeActionRow { width:parent.width; glyph:"remove"; title:qsTr("Remove from history"); visible:page.mode==="history"; onClicked:page.run("remove_history",true) }
                TubeActionRow { width:parent.width; glyph:"retry"; title:qsTr("Retry selected"); visible:page.mode==="jobs"; onClicked:page.run("retry_jobs",false) }
                TubeActionRow { width:parent.width; glyph:"pause"; title:qsTr("Pause selected"); visible:page.mode==="jobs"; onClicked:page.run("pause_jobs",false) }
                TubeActionRow { width:parent.width; glyph:"remove"; title:qsTr("Remove selected"); visible:page.mode==="jobs"; onClicked:page.run("remove_jobs",true) }
            }
            BusyIndicator { anchors.horizontalCenter:parent.horizontalCenter; running:page.busy; visible:running }
        }
        VerticalScrollDecorator {}
    }
}
