import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: heading
    property string title:""
    signal actionsRequested()
    height:Math.max(words.height,actions.height)
    Label {
        id:words
        objectName:"videoHeadingTitle"
        width:Math.max(1,parent.width-actions.width-app.uiPaddingSmall)
        y:Math.max(0,(app.minimumTouchSize-height)/2)
        text:heading.title
        textFormat:Text.PlainText
        wrapMode:Text.WordWrap
        font.pixelSize:Theme.fontSizeMedium*app.textScale
        color:Theme.highlightColor
    }
    TubeIconAction {
        id:actions
        objectName:"videoHeadingActions"
        anchors.right:parent.right
        glyph:"more"; showLabel:false; label:qsTr("Video actions")
        onClicked:heading.actionsRequested()
    }
}
