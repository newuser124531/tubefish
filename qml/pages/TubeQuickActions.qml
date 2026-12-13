import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic
Row {
    id:quick
    property var record:({})
    property bool publishedPlaylist:false
    readonly property bool allowed: !app.backend.privateSession && (publishedPlaylist ? /^[A-Za-z0-9_-]+$/.test(record.id || "") : Logic.durableVideoId(record.id))
    readonly property bool saved: publishedPlaylist ? app.backend.playlists.some(function(p){return p.yt_id===quick.record.id}) : app.backend.watchLaterIds.indexOf(record.id)>=0
    readonly property bool downloaded: !publishedPlaylist && app.backend.downloads.some(function(p){return p.id===quick.record.id && p.kind==="video"})
    height:visible ? app.iconActionSize : 0
    spacing:0
    Repeater {
        model:[{glyph:quick.saved ? "check" : "save",label:quick.saved ? qsTr("Saved") : qsTr("Save"),action:"save"},{glyph:quick.downloaded ? "check" : "download",label:quick.downloaded ? qsTr("Downloaded") : qsTr("Download"),action:"download"},{glyph:"playlist",label:qsTr("Add to playlist"),action:"playlist"}]
        TubeIconAction {
            width:Math.min(app.iconActionSize,quick.width/3); height:quick.height; showLabel:false
            glyph:modelData.glyph; label:modelData.label
            selected: modelData.action === "save" && quick.saved || modelData.action === "download" && quick.downloaded
            enabled:quick.allowed && !(quick.publishedPlaylist && modelData.action==="save" && quick.saved) && !(modelData.action==="download" && quick.downloaded)
            onClicked:{
                var v=quick.record, a=modelData.action
                if(quick.publishedPlaylist){app.playlistQuickAction(v.id,a);return}
                if(a==="save")app.saveForLater(v)
                else if(a==="download")app.backend.download(v.id,v.title,"video")
                else app.pickPlaylist([v])
            }
        }
    }
}
