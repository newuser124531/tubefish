// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/cover/CoverPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    id: cover
    property bool active:false
    property string title:""
    property string channel:""
    property bool playing:false
    property bool hasVideo:false
    readonly property bool showing:status===Cover.Active || status===Cover.Activating
    readonly property real actionInset:coverActionArea && coverActionArea.height>0 ? coverActionArea.height : Theme.itemSizeSmall
    property alias videoSurface:videoSlot
    signal toggle()
    signal stop()
    signal presentationChanged(var surface,bool showing)
    onShowingChanged:presentationChanged(videoSlot,showing)
    Component.onCompleted:presentationChanged(videoSlot,showing)
    Component.onDestruction:presentationChanged(null,false)
    transparent:!active

    Rectangle { anchors.fill:parent; visible:cover.active; color:Theme.darkPrimaryColor }
    Item { id:videoSlot; objectName:"coverVideoSurface"; anchors.fill:parent; anchors.bottomMargin:cover.active ? Math.min(cover.height,words.height+cover.actionInset+2*Theme.paddingMedium) : 0; clip:true }
    Rectangle {
        visible:cover.active
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom }
        height:Math.min(parent.height,words.height+cover.actionInset+2*Theme.paddingMedium)
        gradient:Gradient {
            GradientStop { position:0; color:Theme.rgba(Theme.darkPrimaryColor,0) }
            GradientStop { position:0.4; color:Theme.rgba(Theme.darkPrimaryColor,0.86) }
            GradientStop { position:1; color:Theme.darkPrimaryColor }
        }
    }
    Column {
        id:words
        x:Theme.paddingMedium; width:parent.width-2*x
        y:cover.active ? Math.max(0,parent.height-cover.actionInset-height-Theme.paddingMedium) : (parent.height-height)/2
        spacing:Theme.paddingSmall
        Image { visible:!cover.active || !cover.hasVideo; anchors.horizontalCenter:parent.horizontalCenter; width:Theme.iconSizeLarge; height:width; source:Qt.resolvedUrl("../pages/tube-icons/tubefish-mark.png"); fillMode:Image.PreserveAspectFit }
        Label {
            width:parent.width
            text:cover.active ? cover.title : "TubeFish"
            horizontalAlignment:Text.AlignHCenter
            textFormat:Text.PlainText; wrapMode:Text.WordWrap; maximumLineCount:2; elide:Text.ElideRight
            font.pixelSize:Theme.fontSizeMedium
            color:cover.active ? Theme.lightPrimaryColor : Theme.highlightColor
        }
        Label {
            width:parent.width; visible:cover.active && text.length>0
            text:cover.channel
            horizontalAlignment:Text.AlignHCenter; truncationMode:TruncationMode.Fade
            textFormat:Text.PlainText
            font.pixelSize:Theme.fontSizeExtraSmall
            color:Theme.lightSecondaryColor
        }
    }
    CoverActionList {
        enabled:cover.active
        iconBackground:true
        CoverAction { objectName:"coverToggleAction"; iconSource:app.coverIconSource(cover.playing ? "pause" : "play",app.iconStyle); onTriggered:cover.toggle() }
        CoverAction { objectName:"coverStopAction"; iconSource:app.coverIconSource("stop",app.iconStyle); onTriggered:cover.stop() }
    }
}
