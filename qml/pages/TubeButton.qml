import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: control
    property string text: ""
    property string glyph: ""
    property string trailingGlyph: ""
    property bool compact: false
    property bool emphasized: false
    height: Math.max(app.minimumTouchSize, (compact ? Theme.itemSizeSmall : Theme.itemSizeMedium)*app.densityScale,
                     (glyph || trailingGlyph ? iconWidth : 0) + 2*app.uiPaddingSmall,
                     buttonLabel.implicitHeight + 2*app.uiPaddingSmall)
    implicitWidth: Math.max(app.minimumTouchSize, buttonLabel.implicitWidth + (glyph ? iconWidth + body.spacing : 0) + (trailingGlyph ? iconWidth + body.spacing : 0) + 2*app.uiPaddingMedium)
    width: implicitWidth
    readonly property real iconWidth: Theme.iconSizeSmall * 0.90 * app.iconScale
    Accessible.name: text
    Accessible.role: Accessible.Button
    opacity: enabled ? 1 : 0.38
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
        TubeNavIcon { visible: control.glyph.length > 0; kind: control.glyph || "more"; ink: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk; width: control.iconWidth; anchors.verticalCenter: parent.verticalCenter }
        Label {
            id: buttonLabel
            objectName: "buttonLabel"
            visible: control.text.length > 0
            width: Math.min(implicitWidth, Math.max(1, control.width - 2*app.uiPaddingMedium - (control.glyph ? control.iconWidth + body.spacing : 0) - (control.trailingGlyph ? control.iconWidth + body.spacing : 0)))
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            font.weight: Font.Medium
            color: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk
            elide: Text.ElideRight
        }
        TubeNavIcon { visible: control.trailingGlyph.length > 0; kind: control.trailingGlyph || "chevron"; ink: control.highlighted || control.emphasized ? Theme.highlightColor : app.textInk; width: control.iconWidth * 0.7; anchors.verticalCenter: parent.verticalCenter }
    }
}
