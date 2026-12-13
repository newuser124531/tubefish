import QtQuick 2.0
import QtQuick.Window 2.2
import QtTest 1.0
import Sailfish.Silica 1.0
import "../layout" as Layout

Item {
    width:1080; height:1600
    Layout.LayoutFixture { id:fixture }
    TestCase {
        name:"ScreenLayouts"
        when:windowShown
        function test_all_named_controls_at_all_scales() {
            var sizes=["small","medium","large"],densities=["compact","balanced","comfortable"]
            for(var t=0;t<3;t++)for(var i=0;i<3;i++)for(var d=0;d<3;d++)for(var w=0;w<3;w++) {
                fixture.textSetting=sizes[t];fixture.iconSetting=sizes[i];fixture.densitySetting=densities[d];fixture.width=[320,540,720][w]
                tryVerify(function(){return fixture.checkLayout().length===0},1000,sizes[t]+"/"+sizes[i]+"/"+densities[d]+"/"+fixture.width+": "+fixture.checkLayout().join("; "))
            }
        }
        function test_review_images() {
            fixture.width=720;fixture.textSetting="medium";fixture.iconSetting="large";fixture.densitySetting="compact"
            wait(10)
            fixture.Window.window.update()
            verify(waitForRendering(fixture))
            grabImage(fixture).save("release/layout-controls.png")
        }
    }
}
