import QtQuick 2.0
import Sailfish.Silica 1.0

// No anchors to items outside this component. Each line owns a real height;
// the parent row can grow for larger accessibility fonts and narrow widths.
Column {
    id: metadata
    property string headline: ""
    property string byline: ""
    property string details: ""
    property real titleSize: Theme.fontSizeSmall
    property bool emphasized: false
    spacing: Math.max(1, Math.round(app.uiPaddingSmall / 2))
    height: implicitHeight
    clip: true
    Text {
        width: metadata.width
        height: Math.max(Math.ceil(contentHeight), Math.ceil(font.pixelSize))
        text: metadata.headline
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        color: metadata.emphasized ? Theme.highlightColor : app.textInk
        font.family: Theme.fontFamily
        font.pixelSize: metadata.titleSize*app.textScale
        font.weight: Font.DemiBold
    }
    Text {
        width: metadata.width
        visible: text.length > 0
        height: visible ? Math.max(Math.ceil(contentHeight), Math.ceil(font.pixelSize)) : 0
        text: metadata.byline
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
        elide: Text.ElideRight
        color: app.textMuted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
    }
    Text {
        width: metadata.width
        visible: text.length > 0
        height: visible ? Math.max(Math.ceil(contentHeight), Math.ceil(font.pixelSize)) : 0
        text: metadata.details
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
        elide: Text.ElideRight
        color: app.textMuted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
    }
}
