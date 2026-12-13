import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: nav
    property string section: "home"
    height: Math.max(Theme.itemSizeMedium * app.densityScale, Theme.iconSizeSmall * app.iconScale + Theme.fontSizeExtraSmall * app.textScale + 3 * app.uiPaddingSmall) + app.bottomSafeInset
    Rectangle { anchors.fill: parent; color: app.editorial ? app.uiSurface : Theme.rgba(Theme.overlayBackgroundColor, 0.78) }
    Rectangle { anchors.top: parent.top; width: parent.width; height: Math.max(1, Theme.pixelRatio); color: app.editorial ? app.uiLine : Theme.rgba(Theme.primaryColor, 0.12) }
    Row {
        objectName: "navigationContent"
        anchors { fill: parent; margins: app.uiPaddingSmall; bottomMargin: app.uiPaddingSmall + app.bottomSafeInset }
        Repeater {
            model: [{key:"home", label:qsTr("Home")}, {key:"search", label:qsTr("Search")},
                    {key:"library",label:qsTr("Library")}]
            delegate: BackgroundItem {
                id: tab
                width: (nav.width-2*app.uiPaddingSmall)/3; height: parent.height
                property bool selected: nav.section === modelData.key
                onClicked: app.navigateTo(modelData.key)
                Accessible.name: modelData.accessible || modelData.label
                Column {
                    anchors.centerIn: parent; spacing: Theme.paddingSmall/3
                    Item {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.max(Theme.iconSizeMedium*1.40, Theme.iconSizeSmall*app.iconScale); height: Theme.iconSizeSmall*app.iconScale
                        TubeNavIcon { anchors.centerIn: parent; kind: modelData.key; width: Theme.iconSizeSmall*app.iconScale; ink: tab.selected || tab.highlighted ? Theme.highlightColor : app.textMuted }
                    }
                    Label { width: tab.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                            text: modelData.label; font.pixelSize: Theme.fontSizeExtraSmall * app.textScale; font.weight: tab.selected ? Font.DemiBold : Font.Normal; color: tab.selected || tab.highlighted ? Theme.highlightColor : app.textMuted }
                }
            }
        }
    }
}
