import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: control
    property string title:""
    property bool expanded:false
    property bool busy:false
    implicitHeight:Math.max(app.minimumTouchSize,words.height+2*app.uiPaddingMedium)
    height:implicitHeight
    Accessible.name:(expanded ? qsTr("Hide %1") : qsTr("Show %1")).arg(title)
    Accessible.role:Accessible.Button
    Rectangle { anchors.fill:parent; radius:app.uiPaddingMedium; color:app.surface(control.highlighted) }
    Label {
        id:words
        x:app.uiPaddingMedium; y:(parent.height-height)/2
        width:Math.max(1,parent.width-x-state.width-arrow.width-3*app.uiPaddingMedium)
        text:control.title; textFormat:Text.PlainText; wrapMode:Text.WordWrap
        color:control.highlighted ? Theme.highlightColor : app.textInk
        font.pixelSize:Theme.fontSizeSmall*app.textScale
    }
    Label {
        id:state
        objectName:"sectionToggleState"
        anchors { right:arrow.left; rightMargin:app.uiPaddingSmall; verticalCenter:parent.verticalCenter }
        text:control.expanded ? qsTr("Hide") : qsTr("Show")
        color:control.highlighted ? Theme.highlightColor : app.textMuted
        font.pixelSize:Theme.fontSizeExtraSmall*app.textScale
    }
    TubeNavIcon {
        id:arrow
        anchors { right:parent.right; rightMargin:app.uiPaddingMedium; verticalCenter:parent.verticalCenter }
        visible:!control.busy
        kind:"disclosure"; rotation:control.expanded ? 270 : 90
        width:Theme.iconSizeSmall*0.65
        ink:control.highlighted ? Theme.highlightColor : app.textMuted
    }
    BusyIndicator { anchors.centerIn:arrow; size:BusyIndicatorSize.Small; running:control.busy }
}
