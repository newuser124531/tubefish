import QtQuick 2.0
import QtQuick.Window 2.2
import QtTest 1.0
import "../../qml/pages" as Pages

Item {
    id: app
    property string iconStyle: "sailfish"
    width: 640
    height: 480
    property real textScale: 1
    property real iconScale: 1
    function surface(selected) { return "#202124" }
    Rectangle { anchors.fill: parent; color: "#f4f5f6" }

    Component {
        id: artworkComponent
        Pages.TubeArtwork { width: 240; height: 135 }
    }

    TestCase {
        name: "ArtworkRuntime"
        when: windowShown

        function createArtwork(properties) {
            var item = createTemporaryObject(artworkComponent, app, properties || {})
            verify(item !== null)
            return item
        }

        function verifyRed(item) {
            tryCompare(item, "ready", true)
            app.Window.window.update()
            verify(waitForRendering(item))
            var shot = grabImage(item)
            shot.save("release/artwork-loaded.png")
            var x = Math.floor(item.width / 2)
            var y = Math.floor(item.height / 2)
            compare(shot.red(x, y), 255)
            compare(shot.green(x, y), 0)
            compare(shot.blue(x, y), 0)
            compare(shot.alpha(x, y), 255)
        }

        function test_loaded_image_and_rounded_backing() {
            var item = createArtwork({source: Qt.resolvedUrl("red.png")})
            verifyRed(item)
            var shot = grabImage(item)
            // grabImage captures the window backdrop through rounded corners.
            compare(shot.red(0, 0), 244)
            compare(shot.green(0, 0), 245)
            compare(shot.blue(0, 0), 246)
            compare(shot.red(Math.floor(item.width / 2), 1), 32)
            compare(shot.green(Math.floor(item.width / 2), 1), 33)
            compare(shot.blue(Math.floor(item.width / 2), 1), 36)
        }

        function test_empty_and_failed_sources_keep_fallback() {
            var item = createArtwork()
            verify(!item.ready)
            app.Window.window.update()
            verify(waitForRendering(item))
            compare(grabImage(item).red(20, 20), 32)
            item.source = Qt.resolvedUrl("missing.png")
            wait(100)
            verify(!item.ready)
            app.Window.window.update()
            verify(waitForRendering(item))
            compare(grabImage(item).red(20, 20), 32)
        }

        function test_hide_show_resize_and_recreate() {
            for (var i = 0; i < 12; ++i) {
                var item = createArtwork({source: Qt.resolvedUrl("red.png")})
                verifyRed(item)
                item.visible = false
                wait(10)
                item.width = i % 2 ? 320 : 160
                item.height = i % 2 ? 180 : 90
                item.cornerRadius = i % 3 ? 10 : 0
                item.visible = true
                verifyRed(item)
                item.destroy()
                wait(1)
            }
        }

        function test_decode_budget_for_large_and_small_items() {
            var item = createArtwork({width: 4096, height: 2304,
                                      source: Qt.resolvedUrl("red.png")})
            tryCompare(item, "ready", true)
            var image = findChild(item, "artworkImage")
            verify(image !== null)
            verify(image.sourceSize.width <= 512)
            verify(image.sourceSize.height <= 512)
            item.width = 1
            item.height = 1
            tryCompare(item, "ready", true)
            verify(image.sourceSize.width >= 1)
            verify(image.sourceSize.height >= 1)
            verify(image.width >= 0)
            verify(image.height >= 0)
        }
    }
}
