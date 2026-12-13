import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages

Item {
    id: app
    width: 720; height: 480
    property real iconScale: 1
    property real textScale: 1
    property string iconStyle: "sailfish"
    Component {
        id: playerComponent
        Pages.TransportControls { width:640; height:360; captionTracks:[{lang:"en",name:"English",url:"https://example.test/caption"}] }
    }
    SignalSpy { id:playSpy; signalName:"togglePlay" }
    TestCase {
        name: "PlayerControls"
        when: windowShown
        function init() { app.iconStyle="sailfish";playSpy.clear() }
        function test_existing_player_icon_contract_and_live_style_switch() {
            var player=createTemporaryObject(playerComponent,app)
            verify(player!==null)
            var play=findChild(player,"playerPlayGlyph"),gear=findChild(player,"playerSettingsGlyph"),captions=findChild(player,"captionGlyph")
            verify(play!==null && gear!==null && captions!==null)
            compare(play.highlightColor,Theme.highlightColor)
            compare(play.nativeName,"icon-m-play")
            compare(gear.nativeName,"icon-m-setting")
            compare(captions.definition.text,"CC")
            compare(findChild(player,"audioTrackGlyph").nativeName,"icon-m-file-audio")
            app.iconStyle="original";wait(1)
            verify(play.source.toString().indexOf("play-light.png")>=0)
            verify(gear.source.toString().indexOf("settings-light.png")>=0)
            verify(captions.source.toString().indexOf("captions-light.png")>=0)
        }
        function test_play_action_and_all_menu_sections_still_load() {
            var player=createTemporaryObject(playerComponent,app)
            verify(player!==null)
            playSpy.target=player
            mouseClick(player,player.width/2,player.height/2)
            compare(playSpy.count,1)
            player.playbackMenuOpen=true
            var sections=["quality","audio","speed","captions","translate"]
            for(var i=0;i<sections.length;i++) {
                player.playbackSection=sections[i]
                wait(1)
                compare(player.playbackSection,sections[i])
            }
            player.playbackMenuOpen=false
            compare(player.playbackSection,"")
        }
    }
}
