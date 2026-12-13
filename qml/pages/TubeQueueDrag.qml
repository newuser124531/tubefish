import QtQuick 2.0
import Sailfish.Silica 1.0

// Keep the gesture outside recycled delegates. Persist one move only after release.
Item {
    id: reorder
    property var view: null
    property var items: []
    property bool available: true
    property real handleWidth: Theme.itemSizeSmall * 0.75
    property int sourceIndex: -1
    property int destinationIndex: -1
    property var heldItem: ({})
    property var expectedIds: []
    property real pointerY: 0
    property real grabOffset: 0
    property real rowHeight: Theme.itemSizeLarge
    readonly property bool active: sourceIndex >= 0
    signal moved(int from, int to, string expectedId)
    clip: true

    function indexAtPointer(y) {
        if (!view || height <= 0) return -1
        return view.indexAt(view.contentX + view.width / 2,
                            view.contentY + Math.max(1, Math.min(height - 1, y)))
    }
    function begin(y) {
        var position = indexAtPointer(y)
        if (!available || items.length < 2 || position < 0 || position >= items.length) return false
        view.cancelFlick()
        var row = view.itemAt(view.contentX + view.width / 2, view.contentY + y)
        heldItem = items[position]
        expectedIds = items.map(function(item) { return item.id })
        rowHeight = row ? row.height : Theme.itemSizeLarge
        grabOffset = row ? Math.max(0, Math.min(rowHeight, view.contentY + y - row.y)) : rowHeight / 2
        pointerY = y
        destinationIndex = position
        sourceIndex = position
        return true
    }
    function follow(y) {
        if (!active) return
        pointerY = y
        var position = indexAtPointer(y)
        if (position >= 0) destinationIndex = position
        else if (view.atYBeginning && y < height / 2) destinationIndex = 0
        else if (view.atYEnd && y > height / 2) destinationIndex = items.length - 1
    }
    function sameQueue() {
        if (items.length !== expectedIds.length) return false
        for (var i = 0; i < items.length; i++) if (items[i].id !== expectedIds[i]) return false
        return true
    }
    function cancel() {
        sourceIndex = -1
        destinationIndex = -1
        heldItem = ({})
        expectedIds = []
    }
    function drop(y) {
        if (!active) return
        follow(y)
        var from = sourceIndex, to = destinationIndex, id = heldItem.id
        var valid = available && sameQueue() && to >= 0 && to < items.length
        cancel()
        if (valid && from !== to) moved(from, to, id)
    }
    function scrollAtEdge() {
        if (!active || !view) return
        var edge = Math.min(Theme.itemSizeSmall, height / 4)
        if (edge <= 0) return
        var distance = pointerY < edge ? pointerY - edge : pointerY > height - edge ? pointerY - height + edge : 0
        var speed = Math.max(-1, Math.min(1, distance / edge)) * Theme.paddingLarge
        if (!speed) return
        var top = view.originY, bottom = Math.max(top, top + view.contentHeight - view.height)
        view.contentY = Math.max(top, Math.min(bottom, view.contentY + speed))
        follow(pointerY)
    }
    onAvailableChanged: if (!available) cancel()
    onItemsChanged: cancel()
    onVisibleChanged: if (!visible) cancel()
    onWidthChanged: cancel()
    onHeightChanged: cancel()

    // The handle strip owns the pointer even after its original row scrolls away.
    MouseArea {
        objectName: "queueDragHandle"
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: reorder.handleWidth
        enabled: reorder.available && reorder.items.length > 1
        preventStealing: true
        onPressed: if (!reorder.begin(mouse.y)) mouse.accepted = false
        onPositionChanged: reorder.follow(mouse.y)
        onReleased: reorder.drop(mouse.y)
        onCanceled: reorder.cancel()
    }
    Timer {
        interval: 30
        repeat: true
        running: reorder.active
        onTriggered: reorder.scrollAtEdge()
    }
    Rectangle {
        id: card
        objectName: "queueDragPreview"
        visible: reorder.active
        x: Theme.paddingSmall
        width: Math.max(0, parent.width - 2 * x)
        height: Math.min(reorder.rowHeight, reorder.height)
        y: Math.max(0, Math.min(reorder.height - height, reorder.pointerY - reorder.grabOffset))
        radius: Theme.paddingMedium
        color: Theme.overlayBackgroundColor
        border { color: Theme.highlightColor; width: Math.max(1, Theme.pixelRatio) }
        scale: 1.015
        clip: true
        TubeNavIcon {
            id: grip
            kind: "grip"
            width: Theme.iconSizeSmall * app.iconScale
            anchors { left: parent.left; leftMargin: Theme.paddingSmall; verticalCenter: parent.verticalCenter }
            ink: Theme.highlightColor
        }
        TubeArtwork {
            id: thumbnail
            anchors { left: grip.right; leftMargin: Theme.paddingSmall; verticalCenter: parent.verticalCenter }
            width: Math.min(card.width * 0.20, Theme.itemSizeLarge)
            height: width * 9 / 16
            glyph: "queue"
            source: reorder.active && /^[A-Za-z0-9_-]{11}$/.test(reorder.heldItem.id || "")
                    ? "https://i.ytimg.com/vi/" + reorder.heldItem.id + "/mqdefault.jpg" : ""
        }
        Column {
            anchors { left: thumbnail.right; right: parent.right; leftMargin: Theme.paddingMedium; rightMargin: Theme.paddingMedium; verticalCenter: parent.verticalCenter }
            Label {
                width: parent.width
                text: reorder.heldItem.title || ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.pixelSize: Theme.fontSizeSmall * app.textScale
                color: Theme.primaryColor
            }
            Label {
                width: parent.width
                text: reorder.heldItem.uploader || ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
                color: Theme.secondaryColor
            }
        }
    }
}
