import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

QtObject {
    id: controller
    property bool active: false
    property bool busy: false
    property var keys: []
    property string mode: "videos"
    property var getRows: function(){return []}
    property int available: 0
    property string playlistId: ""
    property var refresh: null
    readonly property int count: keys.length
    onAvailableChanged: {
        if (keys.length) {
            var valid=Logic.selectionKeys(getRows(),mode)
            keys=keys.filter(function(k){return valid.indexOf(k)>=0})
        }
    }
    function contains(row) { return active && keys.indexOf(Logic.selectionKey(row,mode))>=0 }
    function toggle(row) { if(app.backend.privateSession || !Logic.selectionKey(row,mode))return; if (!active) active=true; keys=Logic.toggleSelection(keys,row,mode) }
    function begin(row) {
        if(app.backend.privateSession || !Logic.selectionKey(row,mode))return
        if(!contains(row))toggle(row)
    }
    function direct(action) {
        if(action==="cancel"){clear();return}
        if(action==="all"){selectAll();return}
        if(action==="more"){actions();return}
        if(busy || app.backend.privateSession)return
        var rows=selected(), target=playlistId
        if(!rows.length)return
        if(action==="playlist") {
            app.pickPlaylist(rows,function(){if(controller)controller.clear()})
            return
        }
        if(action==="queue") { if(app.addVideosToQueue(rows))clear(); return }
        var origin=pageStack.currentPage
        var finish=function(result){if(!controller)return; controller.busy=false; if(result && result.ok){controller.clear();if(typeof controller.refresh==="function")controller.refresh()}}
        var apply=function(){
            if(!controller || app.backend.privateSession)return
            controller.busy=true
            if(action==="remove_queue") {
                var state=Logic.removeQueueSelection(app.playQueue,app.playQueueIndex,Logic.selectionKeys(rows,"queue"));finish({ok:app.updateQueue(state.items,state.index)});return
            }
            if(action==="delete_downloads")for(var i=0;i<rows.length;i++)if(app.playbackKind==="local" && app.nowPlaying.active && app.nowPlaying.videoId===rows[i].id)app.nowPlaying.stopRequested()
            app.backend.bulkLibrary(action,rows,target,finish)
        }
        if(action==="video" || action==="audio")apply()
        else Remorse.popupAction(origin,qsTr("Remove %1 selected items").arg(rows.length),apply)
    }
    function selected() { return Logic.selectedRows(getRows(),keys,mode) }
    function reconcile() { var valid=Logic.selectionKeys(getRows(),mode); keys=keys.filter(function(k){return valid.indexOf(k)>=0}) }
    function clear() { keys=[]; active=false }
    function selectAll() { keys=Logic.selectionKeys(getRows(),mode) }
    function actions() {
        var selected=controller.selected()
        if (selected.length && !pageStack.busy)
            pageStack.push(Qt.resolvedUrl("TubeBulkActionsPage.qml"), {records:selected, mode:mode, playlistId:playlistId, selection:controller})
    }
}
