import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

BackgroundItem {
    id: row
    objectName: "relatedVideoRow"
    property var record: ({})
    property real views: 0
    property string posted: ""
    readonly property var metrics: Logic.mediaRowMetrics(width,Theme.horizontalPageMargin,Theme.paddingMedium,app.iconActionSize,0,app.textScale,app.densityScale)
    signal playRequested()
    signal actionsRequested()
    implicitHeight: Math.max(thumb.height,words.height,actions.height)+2*app.uiPaddingMedium
    height: implicitHeight
    Accessible.name: record.title || ""
    onClicked: playRequested()
    onPressAndHold: actionsRequested()
    Rectangle { anchors.fill:parent; color:Theme.rgba(Theme.highlightColor,row.highlighted ? 0.15 : 0) }
    TubeArtwork {
        id: thumb
        objectName: "relatedThumbnail"
        x:Theme.horizontalPageMargin
        y:(row.height-height)/2
        width:row.metrics.thumbnail; height:width*9/16
        source:row.record.thumbnail || ""
        glyph:"play"
        WatchOverlay { anchors.fill:parent; videoId:row.record.id || "" }
        Rectangle {
            visible:(row.record.duration || 0)>0
            anchors { right:parent.right; bottom:parent.bottom; margins:Theme.paddingSmall/2 }
            width:durationLabel.width+Theme.paddingSmall; height:durationLabel.height+Theme.paddingSmall/2
            color:Theme.rgba(Theme.darkPrimaryColor,0.85)
            Label { id:durationLabel; anchors.centerIn:parent; text:Logic.fmtDur(row.record.duration || 0); color:Theme.lightPrimaryColor; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale }
        }
    }
    TubeVideoMetadata {
        id: words
        objectName:"relatedMetadata"
        x:thumb.x+thumb.width+Theme.paddingMedium
        y:(row.height-height)/2
        width:Math.max(1,row.width-x-actions.width-Theme.horizontalPageMargin-Theme.paddingSmall)
        headline:row.record.title || ""
        byline:row.record.uploader || ""
        details:(row.views>0 ? qsTr("%1 views").arg(Logic.fmtCount(row.views)) : "")+(row.posted ? (row.views>0 ? " · " : "")+row.posted : "")
        emphasized:row.highlighted
    }
    TubeIconAction {
        id: actions
        x:parent.width-Theme.horizontalPageMargin-width
        y:(parent.height-height)/2
        glyph:"more"; showLabel:false; label:qsTr("Video actions")
        onClicked:row.actionsRequested()
    }
}
