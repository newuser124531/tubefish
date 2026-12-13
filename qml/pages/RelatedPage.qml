// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/RelatedPage.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// Recommendations for a video — its YouTube autoplay Mix, pulled flat by the engine (no InnerTube).
// Opened from Related videos. Rows use the same playback and action sheet as other lists.
TubePage {
    id: page
    readonly property string tubeSection: "home"
    allowedOrientations: Orientation.All

    property string videoId: ""
    property string seedTitle: ""
    property bool loading: true
    property string errorText: ""

    ListModel { id: relModel }

    function fmtDur(sec) { return Logic.fmtDur(sec) }
    function fmtCount(n) { return Logic.fmtCount(n) }

    function load() {
        page.loading = true
        page.errorText = ""
        app.backend.relatedVideos(page.videoId, function(res) {
            if (!page)          // left before the mix landed → the page (and relModel) are gone
                return
            page.loading = false
            relModel.clear()
            if (!res || !res.ok) {
                page.errorText = (res && res.error) ? res.error : qsTr("no recommendations")
                return
            }
            var items = res.items || []
            for (var i = 0; i < items.length; i++)
                relModel.append(items[i])
        })
    }
    Component.onCompleted: load()

    SilicaListView {
        id: listView
        anchors { fill: parent; bottomMargin: app.browseBottom }
        model: relModel

        header: TubeHeader {
            title: qsTr("Related")
            description: page.seedTitle
        }

        PullDownMenu {
            MenuItem {
                text: qsTr("Reload")
                onClicked: page.load()
            }
        }

        delegate: TubeRelatedRow {
            width:listView.width
            record:Logic.videoRecord(model.id,model.title,model.uploader || "",model.duration || 0,model.thumbnail || "","youtube",model.channel_id || "","")
            views:model.views || 0
            posted:model.posted || ""
            onPlayRequested:app.playItem(record,false,false)
            onActionsRequested:app.videoActions(record,-1,app.backend.privateSession)
        }

        ViewPlaceholder {
            enabled: !page.loading && relModel.count === 0
            text: qsTr("Nothing related")
            hintText: page.errorText
        }

        VerticalScrollDecorator { }
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.loading && relModel.count === 0
    }
}
