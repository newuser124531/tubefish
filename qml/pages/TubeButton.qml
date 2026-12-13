import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: control
    property string text: ""
    property string glyph: ""
    property string trailingGlyph: ""
    property bool compact: false
    property bool emphasized: false
    property bool wrapText: true
    readonly property bool groupControl: true
    readonly property bool grouped: parent && parent.buttonGroup === true
    readonly property bool hasLeading: glyph.length > 0 && leading.hasGlyph
    readonly property bool hasTrailing: trailingGlyph.length > 0
    readonly property real naturalTextWidth: text.length ? Math.ceil(measure.implicitWidth) + Math.ceil(buttonLabel.font.pixelSize * 0.15) : 0
    readonly property real iconWidth: Theme.iconSizeSmall * 0.90 * app.iconScale
    readonly property real leadingWidth: hasLeading ? iconWidth + (text.length ? app.uiPaddingSmall : 0) : 0
    readonly property real trailingWidth: hasTrailing ? iconWidth * 0.7 + (text.length || hasLeading ? app.uiPaddingSmall : 0) : 0
    implicitWidth: Math.max(app.minimumTouchSize,naturalTextWidth+leadingWidth+trailingWidth+2*app.uiPaddingMedium)
    width: grouped ? parent.cellWidth : implicitWidth
    implicitHeight: Math.max(app.minimumTouchSize, (compact ? Theme.itemSizeSmall : Theme.itemSizeMedium)*app.densityScale,
                             body.height + 2*app.uiPaddingSmall)
    height: grouped ? parent.cellHeight : implicitHeight
    Accessible.name: text
    Accessible.role: Accessible.Button
    opacity: enabled ? 1 : 0.38
    // Measure with the same text renderer and font as the visible Silica label.
    Label {
        id: measure
        visible: false
        text: control.text
        textFormat: Text.PlainText
        font: buttonLabel.font
        wrapMode: Text.NoWrap
        elide: Text.ElideNone
    }
    Rectangle {
        anchors.fill: parent
        radius: app.uiPaddingMedium
        color: app.surface(control.emphasized || control.highlighted)
        border.width: control.emphasized ? Math.max(1,Theme.pixelRatio) : 0
        border.color: Theme.rgba(Theme.highlightColor,0.55)
    }
    Item {
        id: body
        objectName: "buttonBody"
        anchors.centerIn: parent
        width: Math.max(1,Math.min(control.width-2*app.uiPaddingMedium,control.naturalTextWidth+control.leadingWidth+control.trailingWidth))
        height: Math.max(control.hasLeading || control.hasTrailing ? control.iconWidth : 0,buttonLabel.height)
        TubeNavIcon {
            id: leading
            objectName: "buttonGlyph"
            visible: control.hasLeading
            kind: control.glyph || "more"
            ink: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            width: control.iconWidth
            anchors { left:parent.left; verticalCenter:parent.verticalCenter }
        }
        Label {
            id: buttonLabel
            objectName: "buttonLabel"
            x: control.leadingWidth
            width: Math.max(1,body.width-control.leadingWidth-control.trailingWidth)
            height: control.text.length ? Math.max(Math.ceil(contentHeight), Math.ceil(font.pixelSize)) : 0
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            textFormat: Text.PlainText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            font.weight: Font.Medium
            color: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            horizontalAlignment: Text.AlignHCenter
            wrapMode: control.wrapText ? Text.WordWrap : Text.NoWrap
            elide: Text.ElideNone
        }
        TubeNavIcon {
            id: trailing
            visible: control.hasTrailing
            kind: control.trailingGlyph || "chevron"
            ink: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            width: control.iconWidth * 0.7
            anchors { right:parent.right; verticalCenter:parent.verticalCenter }
        }
    }
}
