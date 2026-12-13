// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/SubscriptionsPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// All local subscriptions, independent of whether the provider has an account.
TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "following"
        available: page.subscriptions.length
        getRows: function(){return page.subscriptions}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onCollectionViewsChanged:bulkSelection.reconcile(); onPrivateCollectionViewsChanged:bulkSelection.reconcile() }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "subscriptions"
    readonly property bool tubeRoot: true
    allowedOrientations: Orientation.All
    readonly property var subscriptions:Logic.collectionRows(Logic.followingRows(app.backend.subscriptions,app.backend.sourceFollows,"",true),app.backend.collectionView("following"),"following")
    function openChannel(row) {
        if (row.source === "youtube") pageStack.push(Qt.resolvedUrl("ChannelPage.qml"),{channelRef:row.url || row.creator,channelId:row.creator,channelName:row.title,channelThumb:row.thumbnail || ""})
        else pageStack.push(Qt.resolvedUrl("TubeCreatorPage.qml"),{creator:row})
    }
    SilicaListView {
        id: list
        anchors { fill:parent; bottomMargin:app.browseBottom + selectionBar.height }
        model:page.subscriptions
        header:Column {
            width:list.width
            spacing:Theme.paddingSmall
            TubeHeader { selection:bulkSelection; title:qsTr("Following"); filterAvailable:true; filterActive:!!app.backend.collectionView("following").query || !!app.backend.collectionView("following").filter; onFilterClicked:app.collectionFilter("following") }
            Row {
                x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall
                TubeButton { width:(parent.width-parent.spacing)/2; glyph:"search"; compact:true; text:qsTr("Find channels"); onClicked:app.navigateTo("search", "channel") }
                TubeButton { width:(parent.width-parent.spacing)/2; glyph:"plus"; compact:true; text:qsTr("Import"); enabled:!app.backend.privateSession; onClicked:app.importNewpipe() }
            }
            Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale; text:qsTr("%1 channels").arg(page.subscriptions.length) }
        }
        delegate:ListItem {
            id: entry
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession) bulkSelection.begin(modelData)
            TubeSelectionMark { z:3; visible:bulkSelection.active; checked:bulkSelection.contains(modelData); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            width:list.width; contentHeight:Math.max(Theme.itemSizeMedium*app.densityScale,channelWords.height+2*Theme.paddingSmall)
            onClicked:{if(bulkSelection.active)bulkSelection.toggle(modelData);else page.openChannel(modelData)}
            Rectangle { anchors { left:parent.left; right:parent.right; bottom:parent.bottom; leftMargin:Theme.horizontalPageMargin; rightMargin:Theme.horizontalPageMargin } height:Math.max(1,Theme.pixelRatio); color:app.editorial ? app.uiLine : Theme.rgba(Theme.primaryColor,0.09) }
            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor,bulkSelection.contains(modelData) ? 0.17 : 0); visible:bulkSelection.active }
            TubeArtwork {
                id:icon; anchors { left:parent.left; leftMargin:Theme.horizontalPageMargin+entry.selectionInset; verticalCenter:parent.verticalCenter }
                width:Theme.itemSizeSmall; height:width; cornerRadius:width/2; glyph:"channels"
                source:modelData.thumbnail || ""
            }
            TubeIconAction {
                id: unsubscribe; visible:!bulkSelection.active; width:visible ? Theme.itemSizeSmall : 0;
                anchors { right:parent.right; rightMargin:Theme.paddingSmall; verticalCenter:parent.verticalCenter }
                glyph:bulkSelection.active ? (bulkSelection.contains(modelData) ? "check" : "plus") : "check"; label:bulkSelection.active ? qsTr("Toggle selection") : qsTr("Unfollow"); showLabel:false; enabled:!app.backend.privateSession
                onClicked: {
                    if (bulkSelection.active) { bulkSelection.toggle(modelData); return }
                    var row=modelData
                    Remorse.popupAction(page,qsTr("Unfollowing"),function(){if(!app.backend.privateSession)app.backend.bulkLibrary("unsubscribe",[row],"")})
                }
            }
            Column {
                id:channelWords
                anchors { left:icon.right; leftMargin:Theme.paddingMedium; right:unsubscribe.left; rightMargin:Theme.paddingSmall; verticalCenter:parent.verticalCenter }
                Label { width:parent.width; text:modelData.title; font.pixelSize:Theme.fontSizeSmall*app.textScale; font.weight:Font.DemiBold; color:app.textInk; textFormat:Text.PlainText; elide:Text.ElideRight }
                Label { width:parent.width; text:Logic.providerName(modelData.source); color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale; elide:Text.ElideRight }
            }
        }
        footer: TubeEmptyState {
            width: list.width
            visible: page.subscriptions.length === 0
            height: visible ? Math.max(implicitHeight, list.height - (list.headerItem ? list.headerItem.height : 0)) : 0
            glyph: "channels"
            title: qsTr("No channels to show")
            message: app.backend.collectionView("following").filter || app.backend.collectionView("following").query ? qsTr("Clear your filters to see every channel you follow.") : qsTr("Find a channel and tap Follow. No account is needed.")
            actionText: app.backend.collectionView("following").filter || app.backend.collectionView("following").query ? qsTr("Clear filters") : qsTr("Find channels")
            onTriggered: {
                var prefs = app.backend.collectionView("following")
                if (prefs.filter || prefs.query) { prefs.filter=""; prefs.query=""; app.backend.setCollectionView("following",prefs) }
                else app.navigateTo("search", "channel")
            }
        }
        VerticalScrollDecorator {}
    }
}
