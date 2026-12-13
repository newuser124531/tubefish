import QtQuick 2.0
import Sailfish.Silica 1.0

// One touch target, with a discreet press affordance and accessible full label.
BackgroundItem {
    id: control
    property string glyph: "more"
    property string label: ""
    property bool showLabel: true
    property bool selected: false
    property bool originalArtwork: false
    width: app.iconActionSize
    height: showLabel ? Math.max(app.smallRowHeight, body.height + 2*app.uiPaddingSmall) : app.iconActionSize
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
        spacing: app.uiPaddingSmall / 2
        TubeNavIcon {
            objectName: "actionGlyph"
            anchors.horizontalCenter: parent.horizontalCenter
            kind: control.glyph
            originalArtwork: control.originalArtwork
            width: Math.max(1, Math.min(control.width - 2*app.uiPaddingSmall, Theme.iconSizeSmall * app.iconScale))
            ink: control.highlighted || control.selected ? Theme.highlightColor : app.textInk
        }
        Label {
            visible: control.showLabel
            width: control.width
            horizontalAlignment: Text.AlignHCenter
            text: control.label
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
            elide: Text.ElideRight
            color: control.highlighted || control.selected ? Theme.highlightColor : app.textInk
        }
    }
}
