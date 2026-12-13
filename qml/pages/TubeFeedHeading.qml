import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id: heading
    property string caption: ""
    property bool showFollowing: true
    readonly property bool stacked: showFollowing && captionMeasure.implicitWidth + following.implicitWidth + app.uiPaddingMedium > width
    signal followingRequested()
    height: stacked ? captionLabel.height + app.uiPaddingSmall + following.height
                    : Math.max(Theme.itemSizeSmall,captionLabel.height,following.visible ? following.height : 0)
    Label { id:captionMeasure; visible:false; text:heading.caption; font:captionLabel.font; textFormat:Text.PlainText; wrapMode:Text.NoWrap; elide:Text.ElideNone }
    Label {
        id: captionLabel
        objectName: "feedCaption"
        x: 0
        y: heading.stacked ? 0 : (heading.height-height)/2
        width: Math.max(0,heading.stacked || !following.visible ? parent.width : following.x-app.uiPaddingSmall)
        height: Math.max(Math.ceil(contentHeight),Math.ceil(font.pixelSize))
        text: heading.caption
        textFormat: Text.PlainText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
        font.weight: Font.Medium
        color: app.textMuted
        elide: Text.ElideRight
    }
    TubeButton {
        id: following
        objectName: "followingButton"
        visible: heading.showFollowing
        x: heading.stacked ? 0 : parent.width-width
        y: heading.stacked ? captionLabel.height+app.uiPaddingSmall : (heading.height-height)/2
        width: Math.min(implicitWidth,parent.width)
        compact: true
        wrapText: true
        glyph: "following"
        text: qsTr("Following")
        onClicked: heading.followingRequested()
    }
}
