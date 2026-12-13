import QtQuick 2.6
import Sailfish.Silica 1.0

BackgroundItem {
    id: control
    property string text: ""
    property string glyph: ""
    property string trailingGlyph: ""
    property bool compact: false
    property bool emphasized: false
    property bool wrapText: false
    readonly property real naturalTextWidth: Math.ceil(labelMetrics.width)
    readonly property real iconWidth: Theme.iconSizeSmall * 0.90 * app.iconScale
    readonly property real leadingWidth: leading.visible ? iconWidth + body.spacing : 0
    readonly property real trailingWidth: trailing.visible ? iconWidth * 0.7 + body.spacing : 0
    implicitWidth: Math.max(app.minimumTouchSize,naturalTextWidth+leadingWidth+trailingWidth+2*app.uiPaddingMedium)
    width: implicitWidth
    height: Math.max(app.minimumTouchSize, (compact ? Theme.itemSizeSmall : Theme.itemSizeMedium)*app.densityScale,
                     (glyph || trailingGlyph ? iconWidth : 0) + 2*app.uiPaddingSmall,
                     buttonLabel.height + 2*app.uiPaddingSmall)
    Accessible.name: text
    Accessible.role: Accessible.Button
    opacity: enabled ? 1 : 0.38
    TextMetrics { id:labelMetrics; font:buttonLabel.font; text:control.text }
    Rectangle {
        anchors.fill: parent
        radius: app.uiPaddingMedium
        color: app.surface(control.emphasized || control.highlighted)
        border.width: control.emphasized ? Math.max(1,Theme.pixelRatio) : 0
        border.color: Theme.rgba(Theme.highlightColor,0.55)
    }
    Row {
        id: body
        anchors.centerIn: parent
        spacing: app.uiPaddingSmall
        TubeNavIcon {
            id: leading
            objectName: "buttonGlyph"
            visible: control.glyph.length > 0 && hasGlyph
            kind: control.glyph || "more"
            ink: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            width: control.iconWidth
            anchors.verticalCenter: parent.verticalCenter
        }
        Label {
            id: buttonLabel
            objectName: "buttonLabel"
            visible: control.text.length > 0
            width: Math.min(control.naturalTextWidth,Math.max(1,control.width-2*app.uiPaddingMedium-control.leadingWidth-control.trailingWidth))
            height: Math.max(Math.ceil(contentHeight), Math.ceil(font.pixelSize))
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            textFormat: Text.PlainText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            font.weight: Font.Medium
            color: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            wrapMode: control.wrapText ? Text.Wrap : Text.NoWrap
            elide: control.wrapText ? Text.ElideNone : Text.ElideRight
        }
        TubeNavIcon {
            id: trailing
            visible: control.trailingGlyph.length > 0
            kind: control.trailingGlyph || "chevron"
            ink: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            width: control.iconWidth * 0.7
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
