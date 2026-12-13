import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages

Item {
    id:app
    width:720; height:480
    property string iconStyle:"sailfish"
    property real textScale:1
    property real iconScale:1.45
    property real densityScale:0.72
    property real uiPaddingSmall:7.2
    property real uiPaddingMedium:11.5
    property real minimumTouchSize:64
    property real smallRowHeight:64
    property real iconActionSize:64
    property color textInk:"white"
    property color textMuted:"#aaaaaa"
    function surface(selected){return "#202124"}
    Component { id:toggleComponent; Pages.TubeSectionToggle { width:640; title:"Comments" } }
    Component { id:headingComponent; Pages.TubeVideoHeading { width:640; title:"A video title" } }
    Component { id:bellComponent; Pages.TubeNavIcon { kind:"follow" } }
    SignalSpy { id:actionsSpy; signalName:"actionsRequested" }
    TestCase {
        name:"VideoSections"
        when:windowShown
        function test_comments_control_explicitly_shows_both_actions() {
            var toggle=createTemporaryObject(toggleComponent,app)
            var state=findChild(toggle,"sectionToggleState")
            compare(state.text,"Show")
            toggle.clicked.connect(function(){toggle.expanded=!toggle.expanded})
            mouseClick(toggle,toggle.width/2,toggle.height/2)
            compare(state.text,"Hide")
            mouseClick(toggle,toggle.width/2,toggle.height/2)
            compare(state.text,"Show")
        }
        function test_more_is_attached_to_video_title() {
            var heading=createTemporaryObject(headingComponent,app)
            actionsSpy.target=heading;actionsSpy.clear()
            var action=findChild(heading,"videoHeadingActions"),title=findChild(heading,"videoHeadingTitle")
            verify(!action.showLabel)
            verify(action.x>=title.x+title.width)
            mouseClick(action,action.width/2,action.height/2)
            compare(actionsSpy.count,1)
        }
        function test_followed_bell_is_solid_and_unfollowed_bell_is_hollow() {
            var bell=createTemporaryObject(bellComponent,app)
            compare(bell.nativeName,"icon-m-browser-notifications")
            bell.kind="unfollow"
            compare(bell.definition.artwork,"follow-filled")
            compare(bell.color,Theme.primaryColor)
        }
    }
}
