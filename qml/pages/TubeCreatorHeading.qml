import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: heading
    property string channel: ""
    property string avatar: ""
    property bool followed: false
    property bool canFollow: true
    property bool followEnabled: true
    readonly property real nameHeight: Math.max(picture.height,creator.height)
    readonly property bool stacked: picture.width + app.uiPaddingMedium + measure.implicitWidth + app.uiPaddingMedium + follow.implicitWidth > width
    signal followRequested()
    signal creatorRequested()
    height: stacked && canFollow ? nameHeight+app.uiPaddingSmall+follow.height : Math.max(nameHeight,canFollow ? follow.height : 0)
    Label { id:measure; visible:false; text:heading.channel; font:channelLabel.font; textFormat:Text.PlainText; wrapMode:Text.NoWrap; elide:Text.ElideNone }
    Image {
        id: picture
        width: heading.avatar.length ? Theme.iconSizeMedium : 0
        height: width
        y: (heading.nameHeight-height)/2
        source: heading.avatar
        sourceSize: Qt.size(width,height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    BackgroundItem {
        id: creator
        objectName: "creatorNameControl"
        x: picture.width ? picture.width+app.uiPaddingMedium : 0
        width: Math.max(1,heading.width-x-(heading.canFollow && !heading.stacked ? follow.width+app.uiPaddingMedium : 0))
        height: Math.max(app.minimumTouchSize,channelLabel.height)
        onClicked: heading.creatorRequested()
        Label {
            id: channelLabel
            objectName: "creatorName"
            width: parent.width
            y:(parent.height-height)/2
            text: heading.channel
            textFormat:Text.PlainText
            wrapMode: Text.WordWrap
            font.pixelSize: Theme.fontSizeSmall*app.textScale
            color: creator.highlighted ? Theme.highlightColor : Theme.secondaryColor
        }
    }
    TubeButton {
        id: follow
        objectName: "creatorFollowButton"
        width: Math.min(implicitWidth,parent.width)
        x: heading.stacked ? 0 : parent.width-width
        y: heading.stacked ? heading.nameHeight+app.uiPaddingSmall : (heading.height-height)/2
        visible: heading.canFollow
        enabled: heading.followEnabled
        compact: true
        glyph: heading.followed ? "unfollow" : "follow"
        text: heading.followed ? qsTr("Following") : qsTr("Follow")
        onClicked: heading.followRequested()
    }
}
