import QtQuick 2.0
import Sailfish.Silica 1.0

// Equal touch targets; only the active destination carries an accent.
Item {
    id: tabs
    property var options: []
    property string current: ""
    signal chosen(string key)
    height: Math.max(app.minimumTouchSize, Theme.itemSizeSmall * app.densityScale, Theme.fontSizeSmall * app.textScale + 2 * app.uiPaddingMedium)
    Row {
        anchors.fill: parent
        Repeater {
            model: tabs.options
            BackgroundItem {
                id: tab
                width: tabs.width / Math.max(1, tabs.options.length)
                height: tabs.height
                readonly property bool selected: tabs.current === modelData.key
                Accessible.name: modelData.title
                Accessible.role: Accessible.Button
                onClicked: tabs.chosen(modelData.key)
                Label {
                    anchors { fill: parent; leftMargin: app.uiPaddingSmall; rightMargin: app.uiPaddingSmall }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData.title
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
                    font.weight: tab.selected ? Font.DemiBold : Font.Normal
                    color: tab.selected ? Theme.highlightColor : app.textMuted
                }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: app.uiPaddingSmall }
                    height: Math.max(2, Theme.pixelRatio * 2)
                    radius: height / 2
                    visible: tab.selected
                    color: Theme.highlightColor
                }
            }
        }
    }
}
