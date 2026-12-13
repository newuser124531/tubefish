import QtQuick 2.6
import Sailfish.Silica 1.0
import "../logic.js" as Logic
TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "videos"
        available: rows.count
        getRows: function(){return Logic.modelRows(rows,function(r){return Logic.videoRecord(r.id,r.title,r.uploader || page.creator.title,r.duration,r.thumbnail,page.creator.source,page.creator.creator,page.creator.instance)})}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "subscriptions"
    allowedOrientations: Orientation.All
    property var creator: ({})
    property bool loading: false
    property bool more: true
    property int start: 1
    property string errorText: ""
    ListModel { id: rows; dynamicRoles: true }
    function load(reset) {
        if (loading) return
        if (reset) { rows.clear(); start=1; more=true }
        if (!more) return
        loading=true; errorText=""
        app.backend.searchSource(creator.source, creator.creator, start, function(res) {
            if (!page) return
            page.loading=false
            if (!res.ok) { page.errorText=res.error || qsTr("Could not load videos"); return }
            var items=res.items || []
            for (var i=0;i<items.length;i++) rows.append(items[i])
            page.more=!!res.has_more; page.start+=15
        }, true, creator.instance || "")
    }
    Component.onCompleted: load(true)
    SilicaListView {
        id: list
        anchors { fill: parent; bottomMargin: app.browseBottom + selectionBar.height }
        model: rows
        PullDownMenu { MenuItem { text:qsTr("Refresh"); onClicked:page.load(true) } }
        header: Column { width:list.width
            TubeHeader { selection:bulkSelection; title:page.creator.title || qsTr("Creator") }
            Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:Logic.providerName(page.creator.source); color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeSmall * app.textScale }
            TubeButton { x:Theme.horizontalPageMargin; compact:true; glyph:app.backend.isFollowing(page.creator.source,page.creator.creator,page.creator.instance) ? "unfollow" : "follow"; text:app.backend.isFollowing(page.creator.source,page.creator.creator,page.creator.instance) ? qsTr("Following") : qsTr("Follow"); enabled:!app.backend.privateSession; onClicked:app.backend.toggleCreator(page.creator.source,page.creator.creator,page.creator.title,page.creator.instance,"","") }
        }
        delegate: ListItem {
            id:item; width:list.width; contentHeight: Math.max(thumb.height, creatorMetadata.height, overflow.height) + 2*Theme.paddingSmall
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(item.record)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(item.record); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor, bulkSelection.contains(item.record) ? 0.17 : 0); visible:bulkSelection.active }
            property var record:Logic.videoRecord(model.id,model.title,model.uploader || page.creator.title,model.duration,model.thumbnail,page.creator.source,page.creator.creator,page.creator.instance)
            onClicked: { if (bulkSelection.active) bulkSelection.toggle(item.record); else app.playItem(record,false,false) }
            TubeIconAction { id:overflow; visible:!bulkSelection.active; width:visible ? app.iconActionSize : 0; anchors { right:parent.right; rightMargin:Theme.horizontalPageMargin; verticalCenter:parent.verticalCenter } glyph: bulkSelection.active ? "selection" : "more"; label:bulkSelection.active ? qsTr("Toggle selection") : qsTr("Video actions"); showLabel:false; onClicked: { if (bulkSelection.active) bulkSelection.toggle(item.record); else app.videoActions(item.record) } }
            Image {
                id: thumb
                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin+item.selectionInset; verticalCenter: parent.verticalCenter }
                width: Logic.mediaRowMetrics(item.width,Theme.horizontalPageMargin,Theme.paddingMedium,app.iconActionSize,item.selectionInset,app.textScale,app.densityScale).thumbnail
                height: Math.round(width*9/16)
                source: model.thumbnail
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
            }
            TubeVideoMetadata {
                id: creatorMetadata
                x: thumb.x + thumb.width + Theme.paddingMedium
                width: Math.max(1, parent.width - x - overflow.width - Theme.horizontalPageMargin - Theme.paddingSmall)
                anchors.verticalCenter: parent.verticalCenter
                headline: model.title || ""
                byline: model.uploader || ""
                emphasized: item.highlighted
            }
        }
        footer: Column { width:list.width
            BusyIndicator { anchors.horizontalCenter:parent.horizontalCenter; running:page.loading; visible:running; size:BusyIndicatorSize.Small }
            Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:page.errorText; visible:text.length>0; wrapMode:Text.Wrap; color:Theme.secondaryColor }
            TubeButton { width:Math.min(implicitWidth,parent.width-2*Theme.horizontalPageMargin); anchors.horizontalCenter:parent.horizontalCenter; compact:true; glyph:"more"; visible:!page.loading && page.more; text:page.errorText.length ? qsTr("Retry") : qsTr("Load more"); onClicked:page.load(false) }
        }
        ViewPlaceholder { enabled:!page.loading && !page.errorText.length && rows.count===0; text:qsTr("No videos") }
        VerticalScrollDecorator {}
    }
}
