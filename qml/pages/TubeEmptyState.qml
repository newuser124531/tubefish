import QtQuick 2.0
import Sailfish.Silica 1.0

// Lives in the list footer so the header stays usable and short screens can scroll.
Item {
    id: state
    property string title: ""
    property string message: ""
    property string glyph: "play"
    property string actionText: ""
    property bool busy: false
    signal triggered()
    implicitHeight: words.height + 2 * app.uiPaddingLarge
    height: implicitHeight
    Column {
        id: words
        anchors.centerIn: parent
        width: Math.max(1, Math.min(parent.width - 2 * Theme.horizontalPageMargin, Theme.itemSizeLarge * 5))
        spacing: app.uiPaddingMedium
        Item {
            width: parent.width
            height: Theme.iconSizeLarge
            TubeNavIcon { anchors.centerIn: parent; kind: state.glyph; width: Theme.iconSizeLarge; opacity: 0.55; visible: !state.busy }
            BusyIndicator { anchors.centerIn: parent; size: BusyIndicatorSize.Medium; running: state.busy }
        }
        Label {
            width: parent.width
            text: state.title
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeMedium * app.textScale
            font.weight: Font.Medium
            color: app.textInk
        }
        Label {
            width: parent.width
            visible: text.length > 0
            text: state.message
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeSmall * app.textScale
            color: app.textMuted
        }
        TubeButton {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(parent.width, implicitWidth)
            visible: state.actionText.length > 0 && !state.busy
            text: state.actionText
            emphasized: true
            onClicked: state.triggered()
        }
    }
}
