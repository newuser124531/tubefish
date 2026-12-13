import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: card
    property string title: ""
    property string subtitle: ""
    property string artwork: ""
    property string glyph: "playlist"
    height: cover.height + words.height + 3 * app.uiPaddingMedium
    Accessible.name: title + ". " + subtitle
    Accessible.role: Accessible.Button
    Rectangle { anchors.fill: parent; radius: app.uiPaddingMedium; color: app.surface(card.highlighted) }
    TubeArtwork {
        id: cover
        x: app.uiPaddingSmall; y: app.uiPaddingSmall
        width: parent.width - 2 * x; height: width * 9 / 16
        source: app.backend.privateSession ? "" : card.artwork
        glyph: card.glyph
    }
    Column {
        id: words
        x: app.uiPaddingMedium; y: cover.y + cover.height + app.uiPaddingMedium
        width: parent.width - 2 * x
        spacing: app.uiPaddingSmall / 2
        Label { width: parent.width; text: card.title; color: card.highlighted ? Theme.highlightColor : app.textInk; textFormat: Text.PlainText; wrapMode: Text.Wrap; font.pixelSize: Theme.fontSizeSmall * app.textScale; font.weight: Font.DemiBold }
        Label { width: parent.width; text: card.subtitle; color: card.highlighted ? Theme.secondaryHighlightColor : app.textMuted; textFormat: Text.PlainText; wrapMode: Text.Wrap; font.pixelSize: Theme.fontSizeExtraSmall * app.textScale }
    }
}
