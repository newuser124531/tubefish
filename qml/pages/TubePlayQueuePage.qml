import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "queue"
        available: app.playQueue.length
        getRows: function(){return app.playQueue}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "library"
    allowedOrientations: Orientation.All
    onStatusChanged: if (queueDrag && status !== PageStatus.Active) queueDrag.cancel()
    SilicaListView {
        id: queueView
        anchors { fill:parent; bottomMargin:app.browseBottom + selectionBar.height }
        model:app.playQueue
        interactive: !queueDrag.active
        clip: true
        header:Column {
            width:queueView.width; spacing:Theme.paddingSmall
            TubeHeader { selection:bulkSelection; title:qsTr("Playback queue") }
            TubeToggle { text:qsTr("Autoplay next"); checked:app.backend.queueAutoplay; enabled:app.backend.settingsLoaded && !app.backend.interfaceSaving; onClicked:app.backend.interfacePreference("queue_autoplay",!checked) }
            Row {
                x:Theme.horizontalPageMargin; width:parent.width-2*x
                Label { width:parent.width-clear.width; anchors.verticalCenter:parent.verticalCenter; text:qsTr("%1 videos").arg(app.playQueue.length); color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeSmall * app.textScale }
                TubeIconAction { id:clear; glyph:"delete"; label:qsTr("Clear queue"); showLabel:false; enabled:!app.backend.privateSession && app.playQueue.length>0; onClicked:Remorse.popupAction(page,qsTr("Clearing queue"),function(){app.updateQueue([],-1)}) }
            }
        }
        delegate:ListItem {
            id:entry
            enabled: !queueDrag.active
            opacity: queueDrag.active && index === queueDrag.sourceIndex ? 0.22 : 1
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(modelData)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(modelData); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width:queueView.width; contentHeight:Math.max(Theme.itemSizeLarge, queueMetadata.height+2*Theme.paddingSmall, thumb.height+2*Theme.paddingSmall)
            property bool selected:index===app.playQueueIndex && app.nowPlaying.active && app.nowPlaying.videoId===modelData.id
            menu:ContextMenu {
                MenuItem { text:qsTr("Move up"); enabled:index>0 && !app.backend.privateSession; onClicked:app.editQueue(index,index-1) }
                MenuItem { text:qsTr("Move down"); enabled:index<app.playQueue.length-1 && !app.backend.privateSession; onClicked:app.editQueue(index,index+1) }
                MenuItem { text:qsTr("Video actions"); onClicked:app.videoActions(modelData,index) }
            }
            onClicked:{
                if (bulkSelection.active) { bulkSelection.toggle(modelData); return }
                if (app.backend.privateSession) return
                var v=modelData
                if (app.updateQueue(app.playQueue,index)) app.playItem(v,true,false)
            }
            Rectangle {
                anchors { fill:parent; leftMargin:Theme.paddingSmall; rightMargin:Theme.paddingSmall; topMargin:Theme.paddingSmall/2; bottomMargin:Theme.paddingSmall/2 }
                radius:Theme.paddingMedium
                color:Theme.rgba(entry.selected || bulkSelection.contains(modelData) ? Theme.highlightColor : Theme.primaryColor,entry.selected || bulkSelection.contains(modelData) ? 0.17 : 0.045)
            }
            Item {
                id:grip
                anchors { left:parent.left; leftMargin:entry.selectionInset; verticalCenter:parent.verticalCenter }
                width:bulkSelection.active ? 0 : Theme.itemSizeSmall*0.75; height:entry.contentHeight
                TubeNavIcon { anchors.centerIn:parent; kind:"grip"; opacity:queueDrag.available && app.playQueue.length > 1 ? 0.7 : 0.3; visible:!bulkSelection.active }
            }
            Rectangle {
                id:thumb
                anchors { left:grip.right; verticalCenter:parent.verticalCenter }
                width:Math.min(entry.width*0.25,Theme.itemSizeLarge*1.2); height:width*9/16
                radius:Theme.paddingSmall; clip:true
                color:Theme.rgba(Theme.primaryColor,0.09)
                TubeNavIcon { anchors.centerIn:parent; kind:entry.selected ? "play" : "queue" }
                // Derive thumbnails only for the already-known YouTube video; never store URL credentials.
                Image { anchors.fill:parent; asynchronous:true; fillMode:Image.PreserveAspectCrop; source:!app.backend.privateSession && /^[A-Za-z0-9_-]{11}$/.test(modelData.id) ? "https://i.ytimg.com/vi/"+modelData.id+"/mqdefault.jpg" : "" }
            }
            TubeIconAction {
                id:overflow; visible:!bulkSelection.active; width:visible ? Theme.itemSizeSmall : 0;
                anchors { right:parent.right; rightMargin:Theme.paddingSmall; verticalCenter:parent.verticalCenter }
                glyph:bulkSelection.active ? (bulkSelection.contains(modelData) ? "check" : "plus") : "more"; label:bulkSelection.active ? qsTr("Toggle selection") : qsTr("Video actions"); showLabel:false
                onClicked:{if(bulkSelection.active)bulkSelection.toggle(modelData);else app.videoActions(modelData,index)}
            }
            Rectangle {
                objectName: "queueDropMarker"
                visible: queueDrag.active && index === queueDrag.destinationIndex && index !== queueDrag.sourceIndex
                x: Theme.horizontalPageMargin
                width: parent.width - 2*x
                height: Math.max(3 * Theme.pixelRatio, Theme.paddingSmall / 3)
                y: queueDrag.destinationIndex > queueDrag.sourceIndex ? entry.contentHeight - height : 0
                color: Theme.highlightColor
                z: 4
            }
            TubeVideoMetadata {
                id: queueMetadata
                x: thumb.x + thumb.width + Theme.paddingMedium
                width: Math.max(1, parent.width - x - overflow.width - 2*Theme.paddingSmall)
                anchors.verticalCenter: parent.verticalCenter
                headline: modelData.title || ""
                byline: entry.selected ? qsTr("Now playing") : ((modelData.uploader || "") + (modelData.duration ? " · "+Logic.fmtDur(modelData.duration) : ""))
                emphasized: entry.selected
            }
        }
        ViewPlaceholder { enabled:app.playQueue.length===0; text:qsTr("Nothing queued"); hintText:qsTr("Use the video actions menu to add videos.") }
        VerticalScrollDecorator {}
    }
    TubeQueueDrag {
        id: queueDrag
        anchors.fill: queueView
        z: 6
        view: queueView
        items: app.playQueue
        available: !app.backend.privateSession && !bulkSelection.active && app.queueLoaded
        onMoved: {
            var scroll = queueView.contentY
            if (app.editQueue(from, to, expectedId)) {
                queueView.forceLayout()
                queueView.contentY = Math.max(queueView.originY, Math.min(queueView.originY + queueView.contentHeight - queueView.height, scroll))
            }
        }
    }

}
