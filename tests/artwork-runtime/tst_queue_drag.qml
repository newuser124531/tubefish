import QtQuick 2.0
import QtQuick.Window 2.2
import QtTest 1.0
import "../../qml/pages" as Pages
import "../../qml/logic.js" as Logic

Item {
    id: app
    property string iconStyle: "sailfish"
    width: 800; height: 640
    property real iconScale: 1
    property real textScale: 1
    function surface(selected) { return "#202124" }
    Rectangle { anchors.fill: parent; color: "#141414" }

    Component {
        id: sceneComponent
        Item {
            id: scene
            width: 600; height: 440
            property var rows: []
            property int playingIndex: 1
            property int moveCount: 0
            property int bodyClicks: 0
            property int menuClicks: 0
            property int headerClicks: 0
            property alias list: list
            property alias drag: controller
            ListView {
                id: list
                anchors.fill: parent
                clip: true
                model: scene.rows
                interactive: !controller.active
                header: MouseArea {
                    width: list.width; height: 80
                    onClicked: scene.headerClicks++
                }
                delegate: Item {
                    width: list.width; height: index % 2 ? 100 : 80
                    opacity: controller.active && index === controller.sourceIndex ? 0.22 : 1
                    Rectangle { anchors.fill: parent; color: index % 2 ? "#303030" : "#404040" }
                    Text { anchors.centerIn: parent; text: modelData.title; color: "white" }
                    MouseArea { x: 60; width: parent.width-120; height: parent.height; onClicked: scene.bodyClicks++ }
                    MouseArea { anchors.right: parent.right; width: 60; height: parent.height; onClicked: scene.menuClicks++ }
                }
            }
            Pages.TubeQueueDrag {
                id: controller
                anchors.fill: list
                view: list
                items: scene.rows
                z: 5
                onMoved: {
                    var scroll = list.contentY
                    var result = Logic.editQueue(scene.rows, scene.playingIndex, from, to)
                    scene.rows = result.items
                    scene.playingIndex = result.index
                    scene.moveCount++
                    list.forceLayout()
                    list.contentY = Math.max(list.originY, Math.min(list.originY+list.contentHeight-list.height, scroll))
                }
            }
        }
    }
    TestCase {
        name: "QueueDrag"
        when: windowShown
        function makeScene(count) {
            var scene = createTemporaryObject(sceneComponent, app)
            verify(scene !== null)
            var records = []
            for (var i=0; i<count; i++) records.push({id:"row"+i,title:"Queue video "+i,uploader:"Creator "+i})
            scene.rows = records
            scene.list.forceLayout()
            scene.list.positionViewAtBeginning()
            wait(20)
            return scene
        }
        function handle(scene) { return findChild(scene.drag,"queueDragHandle") }
        function rowY(scene, index) {
            for (var y=1; y<scene.height; y++)
                if (scene.list.indexAt(scene.width/2,scene.list.contentY+y)===index) return y+15
            fail("Row is not visible: "+index)
            return -1
        }
        function test_row_lifts_follows_and_commits_only_on_release() {
            var scene = makeScene(12), area=handle(scene)
            var originalId=scene.rows[1].id
            mousePress(area,15,rowY(scene,1))
            verify(scene.drag.active)
            verify(!scene.list.interactive)
            var preview=findChild(scene.drag,"queueDragPreview")
            verify(preview.visible)
            var before=preview.y
            mouseMove(area,15,rowY(scene,2),20)
            verify(preview.y>before)
            compare(scene.drag.destinationIndex,2)
            compare(scene.moveCount,0)
            compare(scene.rows[1].id,originalId)
            app.Window.window.update();verify(waitForRendering(preview))
            grabImage(scene).save("release/queue-drag.png")
            mouseRelease(area,15,rowY(scene,2))
            verify(!scene.drag.active)
            verify(scene.list.interactive)
            compare(scene.moveCount,1)
            compare(scene.rows[2].id,originalId)
            compare(scene.rows[scene.playingIndex].id,originalId)
        }
        function test_upward_drop_and_no_op_tap() {
            var scene=makeScene(5),area=handle(scene)
            var top=rowY(scene,0), bottom=rowY(scene,2)
            mouseClick(area,15,bottom)
            compare(scene.moveCount,0)
            mousePress(area,15,bottom)
            mouseMove(area,15,top,10)
            mouseRelease(area,15,top)
            compare(scene.moveCount,1)
            compare(scene.rows[0].id,"row2")
            compare(scene.rows[scene.playingIndex].id,"row1")
        }
        function test_edge_scroll_keeps_grab_after_source_row_leaves_view() {
            var scene=makeScene(40),area=handle(scene)
            mousePress(area,15,rowY(scene,0))
            var start=scene.list.contentY
            mouseMove(area,15,scene.height-2,20)
            tryVerify(function(){return scene.list.contentY>start+250},2000)
            verify(scene.drag.active)
            compare(scene.drag.heldItem.id,"row0")
            var expected=scene.drag.destinationIndex, scroll=scene.list.contentY
            verify(expected>3)
            mouseRelease(area,15,scene.height-2)
            compare(scene.moveCount,1)
            verify(scene.rows.indexOf(scene.rows.filter(function(r){return r.id==="row0"})[0])>=expected)
            verify(scene.list.contentY>=scroll-1)
        }
        function test_scroll_reaches_both_bounds() {
            var scene=makeScene(8),area=handle(scene)
            mousePress(area,15,rowY(scene,0))
            mouseMove(area,15,scene.height-2,10)
            tryVerify(function(){return scene.list.atYEnd},3000)
            verify(scene.drag.destinationIndex===scene.rows.length-1)
            mouseMove(area,15,2,10)
            tryVerify(function(){return scene.list.atYBeginning},3000)
            compare(scene.drag.destinationIndex,0)
            mouseRelease(area,15,2)
            compare(scene.moveCount,0)
        }
        function test_queue_change_cancels_without_moving_a_different_video() {
            var scene=makeScene(8),area=handle(scene)
            mousePress(area,15,rowY(scene,1))
            mouseMove(area,15,rowY(scene,2),10)
            scene.rows=scene.rows.slice(1)
            verify(!scene.drag.active)
            mouseRelease(area,15,300)
            compare(scene.moveCount,0)
            compare(scene.rows[0].id,"row1")
        }
        function test_private_selection_or_page_change_cancels() {
            var scene=makeScene(8),area=handle(scene)
            mousePress(area,15,rowY(scene,1))
            scene.drag.available=false
            verify(!scene.drag.active)
            mouseRelease(area,15,300)
            compare(scene.moveCount,0)
            scene.drag.available=true
            mousePress(area,15,rowY(scene,1))
            scene.visible=false
            verify(!scene.drag.active)
            mouseRelease(area,15,300)
            compare(scene.moveCount,0)
        }
        function test_resize_cancels_and_in_place_queue_mutation_is_rejected() {
            var scene=makeScene(8),area=handle(scene)
            mousePress(area,15,rowY(scene,1))
            scene.width=500
            verify(!scene.drag.active)
            mouseRelease(area,15,300)
            mousePress(area,15,rowY(scene,1))
            var destination=rowY(scene,2)
            scene.rows[0].id="changed"
            mouseMove(area,15,destination,10)
            mouseRelease(area,15,destination)
            compare(scene.moveCount,0)
        }
        function test_header_body_menu_and_single_item_are_not_dragged() {
            var scene=makeScene(8),area=handle(scene),y=rowY(scene,0)
            mouseClick(scene,15,10)
            compare(scene.headerClicks,1)
            mouseClick(scene,scene.width/2,y)
            compare(scene.bodyClicks,1)
            mouseClick(scene,scene.width-20,y)
            compare(scene.menuClicks,1)
            verify(!scene.drag.active)
            scene.rows=scene.rows.slice(0,1)
            scene.list.forceLayout();scene.list.positionViewAtBeginning();wait(10)
            mouseClick(area,15,rowY(scene,0))
            verify(!scene.drag.active)
            compare(scene.moveCount,0)
        }
    }
}
