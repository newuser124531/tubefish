import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id: tabs
    property var options: []
    property string current: ""
    property int measurementRevision: 0
    readonly property real minimumItemWidth: {
        var revision=measurementRevision, maximum=1
        for(var i=0;i<measurements.count;i++) {
            var item=measurements.itemAt(i)
            if(item)maximum=Math.max(maximum,item.width)
        }
        return maximum
    }
    readonly property real minimumWidth: minimumItemWidth * options.length
    readonly property int columns: Math.max(1,Math.min(options.length,Math.floor(width/minimumItemWidth)))
    readonly property real rowHeight: Math.max(app.minimumTouchSize,Theme.itemSizeSmall*app.densityScale,Theme.fontSizeExtraSmall*app.textScale+2*app.uiPaddingSmall)
    signal chosen(string key)
    height: Math.ceil(options.length/columns) * rowHeight
    Repeater {
        id: measurements
        model: tabs.options
        onItemAdded: tabs.measurementRevision++
        onItemRemoved: tabs.measurementRevision++
        Item {
            visible: false
            width: Math.ceil(metrics.implicitWidth)+2*app.uiPaddingSmall+Math.ceil(metrics.font.pixelSize*0.15)
            height: 0
            Label {
                visible: false
                textFormat: Text.PlainText
                wrapMode: Text.NoWrap
                elide: Text.ElideNone
                id: metrics
                text: modelData.title
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
                font.weight: Font.DemiBold
            }
        }
    }
    Grid {
        width: parent.width
        columns: tabs.columns
        Repeater {
            model: tabs.options
            BackgroundItem {
                id: tab
                width: tabs.width/tabs.columns
                height: tabs.rowHeight
                readonly property bool selected: tabs.current === modelData.key
                Accessible.name: modelData.title
                Accessible.role: Accessible.Button
                onClicked: tabs.chosen(modelData.key)
                Label {
                    anchors { fill:parent; leftMargin:app.uiPaddingSmall; rightMargin:app.uiPaddingSmall }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData.title
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeExtraSmall*app.textScale
                    font.weight: tab.selected ? Font.DemiBold : Font.Normal
                    color: tab.selected ? Theme.highlightColor : app.textMuted
                }
                Rectangle {
                    anchors { left:parent.left; right:parent.right; bottom:parent.bottom; margins:app.uiPaddingSmall }
                    height: Math.max(2,Theme.pixelRatio*2)
                    radius: height/2
                    visible: tab.selected
                    color: Theme.highlightColor
                }
            }
        }
    }
}
