import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: header
    property string title: ""
    property string description: ""
    property bool rootPage: false
    property bool settings: false
    property bool brand: false
    property var selection: null
    property bool filterAvailable: false
    property bool filterActive: false
    property bool refreshAvailable: false
    property bool refreshing: false
    property real safeTop: app.topSafeInset
    readonly property bool selecting: !!selection && selection.active
    signal filterClicked()
    signal refreshClicked()
    width: parent ? parent.width : 0
    height: safeTop + body.height

    Item {
        id: body
        objectName: "headerContent"
        y: header.safeTop
        width: header.width
        readonly property real titleLeft: back.visible ? back.x + back.width + app.uiPaddingSmall
            : brandMark.visible ? brandMark.x + brandMark.width + app.uiPaddingSmall : Theme.horizontalPageMargin
        readonly property bool stacked: actions.width > 0 && width - titleLeft - actions.width - 2*app.uiPaddingSmall < Theme.fontSizeMedium * app.textScale * 4
        height: heading.height + (stacked ? actions.height + app.uiPaddingSmall : 0)
        Item {
            id: heading
            width: parent.width
            height: Math.max(Theme.itemSizeMedium * app.densityScale, words.height + 2*app.uiPaddingMedium, app.iconActionSize + 2*app.uiPaddingSmall)
            TubeIconAction {
                id: back
                anchors { left: parent.left; leftMargin: app.uiPaddingSmall; verticalCenter: parent.verticalCenter }
                visible: header.selecting || !header.rootPage
                showLabel: false
                glyph: header.selecting ? "close" : "back"
                label: header.selecting ? qsTr("Cancel selection") : qsTr("Back")
                onClicked: { if (header.selecting) header.selection.clear(); else if (!pageStack.busy && pageStack.depth > 1) pageStack.pop() }
            }
            Image {
                id: brandMark
                visible: header.brand && !header.selecting
                width: visible ? Theme.iconSizeMedium * app.iconScale : 0
                height: width
                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                source: Qt.resolvedUrl("tube-icons/tubefish-mark.png")
                fillMode: Image.PreserveAspectFit
            }
            Column {
                id: words
                objectName: "headerWords"
                x: body.titleLeft
                y: (heading.height-height)/2
                width: Math.max(0, heading.width-x-(body.stacked ? Theme.horizontalPageMargin : actions.width+2*app.uiPaddingSmall))
                spacing: app.uiPaddingSmall/3
                Label { width: parent.width; text: header.selecting ? qsTr("%1 selected").arg(header.selection.count) : header.title; font.pixelSize: Theme.fontSizeMedium*app.textScale; color: Theme.highlightColor; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                Label { width: parent.width; visible: !header.selecting && header.description.length > 0; text: header.description; font.pixelSize: Theme.fontSizeExtraSmall*app.textScale; color: Theme.secondaryHighlightColor; elide: Text.ElideRight; textFormat: Text.PlainText }
            }
        }
        Row {
            id: actions
            objectName: "headerActions"
            anchors { right: parent.right; rightMargin: app.uiPaddingSmall }
            y: body.stacked ? heading.height : (heading.height-height)/2
            TubeIconAction { visible: header.selecting; width: visible ? app.iconActionSize : 0; showLabel: false; glyph: "select-all"; label: qsTr("Select all visible"); onClicked: header.selection.selectAll() }
            Item {
                width: visible ? app.iconActionSize : 0; height: app.iconActionSize
                visible: !header.selecting && header.refreshAvailable
                TubeIconAction { anchors.fill: parent; visible: !header.refreshing; showLabel: false; glyph: "refresh"; label: qsTr("Refresh feed"); onClicked: header.refreshClicked() }
                BusyIndicator { anchors.centerIn: parent; running: header.refreshing; size: BusyIndicatorSize.Small }
            }
            TubeIconAction { visible: !header.selecting && header.filterAvailable; width: visible ? app.iconActionSize : 0; showLabel: false; glyph: "filter"; label: header.filterActive ? qsTr("Filters active") : qsTr("Sort and filter"); selected: header.filterActive; onClicked: header.filterClicked() }
            TubeIconAction { visible: !header.selecting && header.settings; width: visible ? app.iconActionSize : 0; showLabel: false; glyph: "settings"; label: qsTr("Accounts and settings"); onClicked: if (!pageStack.busy) pageStack.push(Qt.resolvedUrl("SettingsPage.qml")) }
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: Math.max(1, Theme.pixelRatio)
            color: app.editorial ? app.uiLine : Theme.rgba(Theme.primaryColor,0.09)
        }
    }
}
