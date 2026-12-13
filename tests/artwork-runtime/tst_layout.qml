import QtQuick 2.0
import QtQuick.Window 2.2
import QtTest 1.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages
import "../../qml/logic.js" as Logic

Item {
    id: app
    property string iconStyle: "sailfish"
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
    Component { id:glyphComponent; Pages.TubeNavIcon {} }
    Component { id:feedComponent; Pages.TubeFeedHeading { width:640; caption:"Latest from YouTube" } }
    Component { id:tabsComponent; Pages.TubeTabs { width:640; options:[{key:"video",title:"Videos"},{key:"channel",title:"Channels"},{key:"playlist",title:"Playlists"}] } }
    Component { id:rowComponent; Pages.TubeActionRow { width:360; title:"Add to playlist"; glyph:"playlist" } }

    TestCase {
        name: "AdaptiveLayout"
        when: windowShown
        function init() { app.iconStyle="sailfish";app.densitySetting="balanced";app.textSetting="medium";app.iconSetting="medium";app.topSafeInset=0;app.bottomSafeInset=0 }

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

        function test_action_dots_drag_bars_and_distinct_creator_icons() {
            var glyph=createTemporaryObject(glyphComponent,app,{kind:"more"})
            compare(glyph.nativeName,"")
            verify(glyph.source.toString().indexOf("more-light.png")>=0)
            glyph.kind="channels"
            compare(glyph.nativeName,"icon-m-users")
            glyph.kind="subscriptions"
            compare(glyph.nativeName,"icon-m-users")
            glyph.kind="grip"
            var bars=findChild(glyph,"dragBars")
            verify(bars.visible)
            compare(glyph.source.toString(),"")
            app.Window.window.update();verify(waitForRendering(glyph))
            var shot=grabImage(glyph), bands=0,previous=false
            verify(glyph.width <= Theme.iconSizeSmall*0.70)
            for(var y=0;y<Math.floor(glyph.height);y++) {
                var bright=shot.red(Math.floor(glyph.width/2),y)>180
                if(bright&&!previous)bands++
                previous=bright
            }
            compare(bands,3)
        }

        function test_original_action_row_artwork_and_chevron() {
            app.iconStyle="original"
            var row=createTemporaryObject(rowComponent,app)
            var leading=findChild(row,"actionRowGlyph"), trailing=findChild(row,"actionRowChevron")
            compare(leading.definition.artwork,"playlist")
            compare(trailing.definition.artwork,"chevron")
            verify(leading.source.toString().indexOf("playlist-light.png")>=0)
            verify(trailing.source.toString().indexOf("chevron-light.png")>=0)
            var kinds=["save","playlist","download","audio","share","addqueue","next","queue","copy","external","subscribe","check","channels","delete","close"]
            var glyph=createTemporaryObject(glyphComponent,app,{})
            for(var i=0;i<kinds.length;i++) {
                glyph.kind=kinds[i]
                compare(glyph.nativeName,"")
                tryCompare(glyph,"status",Image.Ready)
                verify(glyph.source.toString().indexOf(kinds[i]+"-light.png")>=0)
            }
        }

        function test_source_marks_keep_colour_with_both_ink_colours() {
            var glyph=createTemporaryObject(glyphComponent,app,{kind:"youtube",width:96})
            var mark=findChild(glyph,"serviceMark")
            verify(mark.visible)
            compare(glyph.source.toString(),"")
            tryCompare(mark,"status",Image.Ready)
            for(var i=0;i<2;i++) {
                glyph.ink=i?"#151515":"white"
                app.Window.window.update();verify(waitForRendering(glyph))
                var shot=grabImage(glyph)
                verify(shot.red(20,48)>150)
                verify(shot.red(20,48)>shot.green(20,48)*2)
            }
            glyph.kind="peertube"
            tryCompare(mark,"status",Image.Ready)
            app.Window.window.update();verify(waitForRendering(glyph))
            var peer=grabImage(glyph), coloured=0
            for(var y=4;y<92;y+=4)for(var x=4;x<92;x+=4)
                if(peer.red(x,y)>170 && peer.red(x,y)>peer.blue(x,y)*1.5)coloured++
            verify(coloured>10)
            grabImage(glyph).save("release/source-icon-colour.png")
        }
        function test_one_style_updates_buttons_rows_and_action_icons_together() {
            var button=createTemporaryObject(buttonComponent,app,{glyph:"download"})
            var row=createTemporaryObject(rowComponent,app,{glyph:"download"})
            var action=createTemporaryObject(iconComponent,app,{glyph:"download"})
            var glyphs=[findChild(button,"buttonGlyph"),findChild(row,"actionRowGlyph"),findChild(action,"actionGlyph")]
            for(var i=0;i<glyphs.length;i++)compare(glyphs[i].nativeName,"icon-m-cloud-download")
            app.iconStyle="original";wait(1)
            for(var j=0;j<glyphs.length;j++)verify(glyphs[j].source.toString().indexOf("download-light.png")>=0)
            app.iconStyle="sailfish";wait(1)
            for(var k=0;k<glyphs.length;k++)compare(glyphs[k].nativeName,"icon-m-cloud-download")
        }
        function test_following_label_has_room_at_narrow_widths_and_large_scales() {
            app.textSetting="large";app.iconSetting="large";app.densitySetting="compact"
            var heading=createTemporaryObject(feedComponent,app,{width:320})
            var button=findChild(heading,"followingButton"),label=findChild(button,"buttonLabel")
            wait(1)
            verify(heading.stacked)
            verify(!label.truncated)
            verify(label.contentWidth<=label.width+1)
            verify(button.x>=0 && button.x+button.width<=heading.width+1)
            verify(button.y+button.height<=heading.height+1)
            heading.width=220;wait(1)
            verify(!label.truncated)
            verify(label.contentWidth<=label.width+1)
            verify(label.height+2*app.uiPaddingSmall<=button.height+1)
            heading.width=800;wait(1)
            verify(!label.truncated)
        }
        function test_tabs_wrap_before_their_labels_are_cut() {
            app.textSetting="large";app.densitySetting="compact"
            var tabs=createTemporaryObject(tabsComponent,app,{width:320})
            wait(1)
            verify(tabs.columns<3)
            verify(tabs.width/tabs.columns>=tabs.minimumItemWidth-1)
            verify(tabs.height>=tabs.rowHeight*2)
            tabs.width=1000;wait(1)
            compare(tabs.columns,3)
            compare(tabs.height,tabs.rowHeight)
        }
        function test_small_accept_is_scaled_in_a_normal_action_box() {
            var select=createTemporaryObject(glyphComponent,app,{kind:"select-all"})
            var normal=createTemporaryObject(glyphComponent,app,{kind:"settings"})
            var rendered=findChild(select,"monochromeGlyph")
            compare(select.nativeName,"icon-s-accept")
            compare(select.width,normal.width)
            verify(rendered.width>=normal.width*0.85 && rendered.width<=normal.width)
            compare(rendered.sourceSize.width,Math.ceil(rendered.width))
        }

    }
}
