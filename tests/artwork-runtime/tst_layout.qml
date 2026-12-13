import QtQuick 2.0
import QtQuick.Window 2.2
import QtTest 1.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages
import "../../qml/logic.js" as Logic

Item {
    id: app
    width: 800; height: 640
    property string densitySetting: "balanced"
    property string textSetting: "medium"
    property string iconSetting: "medium"
    readonly property var appearance: Logic.appearanceScales(densitySetting, textSetting, iconSetting)
    readonly property real textScale: appearance.text
    readonly property real iconScale: appearance.icons
    readonly property real densityScale: appearance.density
    readonly property real uiPaddingSmall: Theme.paddingSmall*densityScale
    readonly property real uiPaddingMedium: Theme.paddingMedium*densityScale
    readonly property real uiPaddingLarge: Theme.paddingLarge*densityScale
    readonly property real minimumTouchSize: Theme.itemSizeSmall
    readonly property real smallRowHeight: Math.max(minimumTouchSize,Theme.itemSizeSmall*densityScale)
    readonly property real iconActionSize: Math.max(smallRowHeight,Theme.iconSizeSmall*iconScale+2*uiPaddingSmall)
    property real topSafeInset: 0
    property real bottomSafeInset: 0
    property bool editorial: true
    property color textInk: "white"
    property color textMuted: "#aaaaaa"
    property color uiLine: "#444444"
    property color uiSurface: "#202124"
    function surface(selected) { return selected ? "#335566" : "#202124" }
    function navigateTo(section) {}
    Rectangle { anchors.fill:parent; color:"#141414" }

    Component { id:buttonComponent; Pages.TubeButton { width:360; text:"Play a video"; glyph:"play" } }
    Component { id:iconComponent; Pages.TubeIconAction { glyph:"settings"; showLabel:false } }
    Component { id:headerComponent; Pages.TubeHeader { title:"A longer screen title"; rootPage:true; settings:true; brand:true; filterAvailable:true; refreshAvailable:true } }
    Component { id:navComponent; Pages.TubeNavigation { width:640 } }

    TestCase {
        name: "AdaptiveLayout"
        when: windowShown
        function init() { app.densitySetting="balanced";app.textSetting="medium";app.iconSetting="medium";app.topSafeInset=0;app.bottomSafeInset=0 }

        function test_text_and_icon_preferences_change_actual_controls() {
            var button=createTemporaryObject(buttonComponent,app)
            var icon=createTemporaryObject(iconComponent,app)
            var label=findChild(button,"buttonLabel"), glyph=findChild(icon,"actionGlyph")
            verify(label!==null && glyph!==null)
            app.textSetting="small";app.iconSetting="small";wait(1)
            var smallText=label.font.pixelSize, smallIcon=glyph.width
            app.textSetting="large";app.iconSetting="large";wait(1)
            verify(label.font.pixelSize>smallText*1.5)
            verify(glyph.width>smallIcon*1.8)
            verify(glyph.width<=icon.width)
            verify(button.height>=label.height)
        }

        function test_density_changes_control_geometry() {
            var button=createTemporaryObject(buttonComponent,app)
            var nav=createTemporaryObject(navComponent,app)
            app.densitySetting="compact";wait(1)
            var compactButton=button.height, compactNav=nav.height
            app.densitySetting="comfortable";wait(1)
            verify(button.height>compactButton*1.5)
            verify(nav.height>compactNav*1.2)
        }

        function test_compact_controls_keep_native_touch_height_and_accent() {
            app.densitySetting="compact";app.iconSetting="small";app.textSetting="small"
            var button=createTemporaryObject(buttonComponent,app)
            var icon=createTemporaryObject(iconComponent,app)
            var glyph=findChild(icon,"actionGlyph")
            verify(button.height>=Theme.itemSizeSmall)
            verify(icon.height>=Theme.itemSizeSmall)
            icon.selected=true;wait(1)
            compare(glyph.color,Theme.highlightColor)
            icon.selected=false;wait(1)
            compare(glyph.color,app.textInk)
            verify(glyph.source.toString().indexOf("image://theme/icon-m-setting")===0)
        }

        function test_notch_padding_and_large_controls_fit() {
            app.topSafeInset=52;app.textSetting="large";app.iconSetting="large";app.densitySetting="comfortable"
            var header=createTemporaryObject(headerComponent,app,{width:320})
            var body=findChild(header,"headerContent"), words=findChild(header,"headerWords"), actions=findChild(header,"headerActions")
            wait(1)
            compare(body.y,52)
            verify(words.width>0)
            verify(actions.y>=words.y+words.height)
            verify(actions.x>=0 && actions.x+actions.width<=header.width)
            verify(body.y+actions.y+actions.height<=header.height)
            var padded=header.height
            app.topSafeInset=0;wait(1)
            compare(header.height,padded-52)
            header.width=720;wait(1)
            verify(words.width>0 && actions.x>=0)
            app.Window.window.update();verify(waitForRendering(header))
            grabImage(header).save("release/layout-large.png")
        }

        function test_inverted_portrait_navigation_clears_cutout() {
            app.bottomSafeInset=52
            var nav=createTemporaryObject(navComponent,app)
            var content=findChild(nav,"navigationContent")
            wait(1)
            verify(content.y+content.height<=nav.height-52)
        }
    }
}
