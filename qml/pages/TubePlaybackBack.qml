import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: control
    property string text: ""
    property color ink: Theme.lightPrimaryColor
    width: parent.width
    height: Math.max(Theme.itemSizeSmall,words.height+2*Theme.paddingSmall)
    Accessible.name: text
    Accessible.role: Accessible.Button
    Rectangle { anchors.fill:parent; color:Theme.rgba(control.ink,control.highlighted ? 0.20 : 0) }
    TubeNavIcon {
        id: arrow
        anchors { left:parent.left; leftMargin:Theme.paddingMedium; verticalCenter:parent.verticalCenter }
        kind: "back"
        width: Theme.iconSizeSmall*0.65
        ink: control.ink
    }
    Label {
        id: words
        anchors { left:arrow.right; leftMargin:Theme.paddingSmall; right:parent.right; rightMargin:Theme.paddingMedium; verticalCenter:parent.verticalCenter }
        text: control.text
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.pixelSize: Theme.fontSizeSmall*app.textScale
        color: control.ink
    }
}
