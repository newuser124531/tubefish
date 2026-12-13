import QtQuick 2.6
import Sailfish.Silica 1.0

BackgroundItem {
    id: action
    property string title: ""
    property string subtitle: ""
    property string glyph: ""
    property bool originalArtwork: false
    property bool flat: false
    height: Math.max(app.minimumTouchSize, (flat ? Theme.itemSizeSmall : Theme.itemSizeMedium)*app.densityScale,
                     words.height + 2 * app.uiPaddingSmall, leadingIcon.height + 2 * app.uiPaddingSmall)
    Accessible.name: title
    Accessible.role: Accessible.Button
    Rectangle {
        anchors { fill: parent; topMargin: app.uiPaddingSmall / 2; bottomMargin: app.uiPaddingSmall / 2 }
        radius: app.uiPaddingMedium
        color: app.surface(action.highlighted)
        opacity: action.flat && !action.highlighted ? 0 : 1
    }
    TubeNavIcon {
        id: leadingIcon
        objectName: "actionRowGlyph"
        anchors { left: parent.left; leftMargin: app.uiPaddingMedium; verticalCenter: parent.verticalCenter }
        ink: action.highlighted ? Theme.highlightColor : app.textInk
        kind: action.glyph || "more"
        originalArtwork: action.originalArtwork
        visible: action.glyph.length > 0
        width: visible ? Theme.iconSizeSmall*app.iconScale : 0
    }
    Column {
        id: words
        anchors { left: leadingIcon.visible ? leadingIcon.right : parent.left; right: chevron.left; leftMargin: app.uiPaddingMedium; rightMargin: app.uiPaddingMedium; verticalCenter: parent.verticalCenter }
        spacing: app.uiPaddingSmall / 2
        Label {
            width: parent.width
            text: action.title
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSizeSmall*app.textScale
            font.weight: Font.Medium
            color: action.highlighted ? Theme.highlightColor : app.textInk
            wrapMode: Text.Wrap
        }
        Label {
            width: parent.width
            visible: action.subtitle.length > 0
            text: action.subtitle
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
            color: action.highlighted ? Theme.secondaryHighlightColor : app.textMuted
            wrapMode: Text.Wrap
        }
    }
    TubeNavIcon {
        id: chevron
        objectName: "actionRowChevron"
        anchors { right: parent.right; rightMargin: app.uiPaddingMedium; verticalCenter: parent.verticalCenter }
        ink: action.highlighted ? Theme.secondaryHighlightColor : app.textMuted
        kind: "chevron"
        originalArtwork: action.originalArtwork
        width: Theme.iconSizeSmall * 0.68 * app.iconScale
        opacity: 0.65
    }
}
