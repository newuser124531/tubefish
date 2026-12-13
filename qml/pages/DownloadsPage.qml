// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/DownloadsPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

TubePage {
    id: page
    readonly property string tubeSection: "library"
    allowedOrientations: Orientation.All
    readonly property var visibleRows:Logic.collectionRows(app.backend.downloads,app.backend.collectionView("downloads"),"downloads")
    function chooseFilter(key) {
        var prefs = app.backend.collectionView("downloads")
        prefs.filter = key
        app.backend.setCollectionView("downloads", prefs)
    }
    function resetFilters() {
        var prefs = app.backend.collectionView("downloads")
        prefs.filter = ""; prefs.query = ""
        app.backend.setCollectionView("downloads", prefs)
    }
    TubeSelection {
        id: bulkSelection
        mode:"downloads"
        available:page.visibleRows.length
        getRows:function(){return page.visibleRows.map(function(r){return {id:r.id,kind:r.kind,title:r.title,uploader:r.uploader || "",duration:r.duration || 0}})}
    }
    TubeSelectionBar { id:selectionBar; selection:bulkSelection; z:5; anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom } }
    Connections { target:app.backend; onCollectionViewsChanged:bulkSelection.reconcile(); onPrivateCollectionViewsChanged:bulkSelection.reconcile() }
    Connections { target:app.backend; onPrivateSessionChanged:if(app.backend.privateSession)bulkSelection.clear() }
    Component.onCompleted: { app.backend.loadDownloads(); app.backend.loadQueue(false) }
    SilicaListView {
        id:listView
        anchors { fill:parent; bottomMargin:app.browseBottom+selectionBar.height }
        model:page.visibleRows
        header:Column {
            width:listView.width; spacing:Theme.paddingSmall
            TubeHeader { selection:bulkSelection; title:qsTr("Downloads"); filterAvailable:true; filterActive:!!app.backend.collectionView("downloads").query || !!app.backend.collectionView("downloads").filter; onFilterClicked:app.collectionFilter("downloads") }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"download"; title:qsTr("Download queue"); subtitle:qsTr("%1 pending").arg(app.backend.downloadQueue.length); onClicked:pageStack.push(Qt.resolvedUrl("TubeDownloadQueuePage.qml")) }
            TubeTabs {
                x: Theme.horizontalPageMargin; width: parent.width - 2*x
                visible: !bulkSelection.active
                options: [{key:"",title:qsTr("All")},{key:"video",title:qsTr("Video")},{key:"audio",title:qsTr("Audio")}]
                current: app.backend.collectionView("downloads").filter
                onChosen: page.chooseFilter(key)
            }
        }
        delegate:ListItem {
            id:item; width:listView.width; contentHeight:Math.max(Theme.itemSizeLarge,meta.height+2*Theme.paddingMedium)
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(modelData)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(modelData); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            Rectangle {
                anchors { fill:parent; leftMargin:Theme.horizontalPageMargin; rightMargin:Theme.horizontalPageMargin; topMargin:Theme.paddingSmall/2; bottomMargin:Theme.paddingSmall/2 }
                radius:Theme.paddingMedium
                color:Theme.rgba( bulkSelection.contains(modelData) ? Theme.highlightColor : Theme.primaryColor, bulkSelection.contains(modelData) ? 0.18 : 0.045)
            }
            Rectangle {
                id:tile
                anchors { left:parent.left; leftMargin:Theme.horizontalPageMargin+item.selectionInset+Theme.paddingSmall; verticalCenter:parent.verticalCenter }
                width:Theme.itemSizeMedium; height:width; radius:Theme.paddingMedium; color:Theme.rgba(Theme.primaryColor,0.08)
                TubeNavIcon { anchors.centerIn:parent; kind:modelData.kind==="audio" ? "audio" : "play"; width:Theme.iconSizeMedium }
            }
            TubeIconAction {
                id:overflow; visible:!bulkSelection.active; width:visible ? Theme.itemSizeSmall : 0;
                anchors { right:parent.right; rightMargin:Theme.horizontalPageMargin; verticalCenter:parent.verticalCenter }
                glyph:bulkSelection.active ? (bulkSelection.contains(modelData) ? "check" : "plus") : "more"
                label:bulkSelection.active ? qsTr("Toggle selection") : qsTr("Download actions")
                showLabel:false; enabled:!app.backend.privateSession
                onClicked:{
                    if(bulkSelection.active)bulkSelection.toggle(modelData)
                    else pageStack.push(Qt.resolvedUrl("TubeBulkActionsPage.qml"),{records:[{id:modelData.id,kind:modelData.kind,title:modelData.title}],mode:"downloads"})
                }
            }
            TubeVideoMetadata {
                id:meta; x:tile.x+tile.width+Theme.paddingMedium; width:Math.max(1,parent.width-x-overflow.width-Theme.horizontalPageMargin-Theme.paddingSmall)
                anchors.verticalCenter:parent.verticalCenter
                headline:modelData.title || ""; byline:modelData.kind==="audio" ? qsTr("Audio") : qsTr("Video"); emphasized:bulkSelection.contains(modelData)
            }
            onClicked:{if(bulkSelection.active)bulkSelection.toggle(modelData);else pageStack.push(Qt.resolvedUrl("LocalPlayerPage.qml"),{title:modelData.title,path:modelData.path,kind:modelData.kind,videoId:modelData.id})}
        }
        footer: TubeEmptyState {
            width: listView.width
            visible: page.visibleRows.length === 0
            height: visible ? Math.max(implicitHeight, listView.height - (listView.headerItem ? listView.headerItem.height : 0)) : 0
            glyph: "download"
            title: app.backend.downloads.length ? qsTr("No matching downloads") : qsTr("Your offline collection")
            message: app.backend.downloads.length ? qsTr("Try another media type or clear your filters.") : qsTr("Download a video or audio track to watch or listen without a connection.")
            actionText: app.backend.downloads.length ? qsTr("Clear filters") : qsTr("Find videos")
            onTriggered: if (app.backend.downloads.length) page.resetFilters(); else app.navigateTo("search", "video")
        }
        VerticalScrollDecorator {}
    }
}
