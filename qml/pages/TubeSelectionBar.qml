import QtQuick 2.0
import Sailfish.Silica 1.0
Item {
    id:bar
    property var selection
    readonly property string mode:selection ? selection.mode : ""
    readonly property bool videos:["videos","playlist","history","downloads","queue"].indexOf(mode)>=0
    visible:!!selection && selection.active && !app.backend.privateSession
    height:visible ? Theme.itemSizeMedium+Theme.paddingSmall : 0
    Rectangle { anchors.fill:parent; color:app.editorial ? app.uiSurface : Theme.overlayBackgroundColor }
    Rectangle { anchors { top:parent.top; left:parent.left; right:parent.right }
 height:Math.max(1,Theme.pixelRatio); color:Theme.rgba(Theme.primaryColor,0.14) }
    Row {
        anchors { fill:parent; leftMargin:Theme.horizontalPageMargin; rightMargin:Theme.horizontalPageMargin }
        Repeater {
            id:buttons
            model: {
                var a=[{glyph:"close",label:qsTr("Cancel"),action:"cancel"},{glyph:"select-all",label:qsTr("All"),action:"all"}]
                if(bar.videos && bar.mode!=="downloads")a.push({glyph:"download",label:qsTr("Download"),action:"video"})
                if(bar.videos)a.push({glyph:"add-playlist",label:qsTr("Playlist"),action:"playlist"})
                if(bar.videos && bar.mode!=="queue")a.push({glyph:"add-queue",label:qsTr("Queue"),action:"queue"})
                var remove=({downloads:"delete_downloads",following:"unsubscribe",playlists:"delete_playlists",playlist:"remove_playlist",queue:"remove_queue",history:"remove_history",jobs:"remove_jobs"})[bar.mode]
                if(remove)a.push({glyph:bar.mode==="following" ? "unfollow" : ["downloads","playlists"].indexOf(bar.mode)>=0 ? "delete" : "remove",label:qsTr("Remove"),action:remove})
                a.push({glyph:"more",label:qsTr("More"),action:"more"})
                return a
            }
            TubeIconAction {
                width:parent.width/Math.max(1,buttons.count)
                height:parent.height; showLabel:false; glyph:modelData.glyph; label:modelData.label
                enabled:!!bar.selection && (modelData.action==="cancel" || modelData.action==="all" || (bar.selection.count>0 && !bar.selection.busy))
                onClicked:bar.selection.direct(modelData.action)
            }
        }
    }
}
