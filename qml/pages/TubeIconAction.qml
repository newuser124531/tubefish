import QtQuick 2.0
import Sailfish.Silica 1.0

// One touch target, with a discreet press affordance and accessible full label.
BackgroundItem {
    id: control
    property string glyph: "more"
    property string label: ""
    property bool showLabel: true
    property bool selected: false
    readonly property bool groupControl: true
    readonly property bool grouped: parent && parent.buttonGroup === true
    implicitWidth: Math.max(app.iconActionSize,showLabel ? Math.ceil(captionMeasure.implicitWidth)+2*app.uiPaddingSmall : 0)
    width: grouped ? parent.cellWidth : app.iconActionSize
    implicitHeight: showLabel ? Math.max(app.minimumTouchSize, body.height + 2*app.uiPaddingSmall) : app.iconActionSize
    height: grouped ? parent.cellHeight : implicitHeight
    Label { id:captionMeasure; visible:false; text:control.label; font:caption.font; textFormat:Text.PlainText; wrapMode:Text.NoWrap; elide:Text.ElideNone }
    opacity: enabled ? 1 : 0.4
    Accessible.name: label
    Accessible.role: Accessible.Button
    Rectangle {
        anchors.centerIn: parent
        width: parent.width - app.uiPaddingSmall
        height: parent.height - app.uiPaddingSmall
        radius: app.uiPaddingMedium
        color: Theme.rgba(Theme.highlightColor,control.highlighted || control.selected ? 0.20 : 0)
    }
    Column {
        id: body
        anchors.centerIn: parent
        width:Math.max(1,control.width-2*app.uiPaddingSmall)
        spacing: app.uiPaddingSmall / 2
        TubeNavIcon {
            objectName: "actionGlyph"
            anchors.horizontalCenter: parent.horizontalCenter
            kind: control.glyph
            active: control.selected
            highlighted: control.highlighted
            width: Math.max(1, Math.min(control.width - 2*app.uiPaddingSmall, Theme.iconSizeSmall * app.iconScale))
            ink: control.highlighted || control.selected ? Theme.highlightColor : app.textInk
        }
        Label {
            id: caption
            objectName:"actionLabel"
            visible: control.showLabel
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: control.label
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
            wrapMode:Text.WordWrap
            elide: Text.ElideNone
            color: control.highlighted || control.selected ? Theme.highlightColor : app.textInk
        }
    }
}
