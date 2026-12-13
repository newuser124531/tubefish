import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0
import "../../qml" as App
import "../../qml/cover" as Covers
import "../../qml/IconDefinitions.js" as Icons

Item {
    id:app
    width:720; height:640
    property string iconStyle:"sailfish"
    function coverIconSource(kind,style) { var icon=Icons.coverDefinition(kind,style); return icon.native ? "image://theme/"+icon.native : "../../qml/pages/tube-icons/"+icon.artwork+"-light.png" }
    Item { id:pageSurface; width:640; height:360 }
    Item { id:miniSurface; width:160; height:90 }
    Item {
        id:gst
        property bool decoding:true
        property int repaintCount:0
        property int starts:0
        property int stops:0
        property string videoUrl:"unchanged-video"
        function setVideoActive(on) { decoding=on }
        function requestRepaint() { repaintCount++ }
        function play() { starts++ }
        function stop() { stops++ }
    }
    Item { id:media; property string source:"unchanged-local-or-hls" }
    Component { id:coverComponent; Covers.CoverPage { width:240; height:360; active:true; hasVideo:true; title:"A playing video"; channel:"Example" } }
    Component { id:presentationComponent; App.PlaybackPresentation { gstItem:gst; mediaItem:media; ownerSurface:pageSurface; hasVideo:true; hasPlayback:true } }
    SignalSpy { id:toggleSpy; signalName:"toggle" }
    SignalSpy { id:stopSpy; signalName:"stop" }
    TestCase {
        name:"CoverPresentation"
        when:windowShown
        function init() { gst.decoding=true;gst.repaintCount=0;gst.starts=0;gst.stops=0;app.iconStyle="sailfish" }
        function test_same_renderer_moves_to_cover_and_back_without_changing_owner() {
            var cover=createTemporaryObject(coverComponent,app), presenter=createTemporaryObject(presentationComponent,app)
            verify(cover && presenter)
            presenter.coverSurface=cover.videoSurface
            presenter.foreground=false;presenter.coverVisible=true
            tryCompare(gst,"parent",cover.videoSurface)
            compare(presenter.ownerSurface,pageSurface)
            verify(presenter.coverActive && presenter.decoderWanted)
            compare(gst.videoUrl,"unchanged-video")
            wait(850)
            verify(gst.decoding)
            presenter.foreground=true
            tryCompare(gst,"parent",pageSurface)
            compare(presenter.ownerSurface,pageSurface)
            compare(gst.videoUrl,"unchanged-video")
            compare(gst.starts,0);compare(gst.stops,0)
        }
        function test_hls_and_local_output_move_together_and_freeze_when_cover_hidden() {
            var cover=createTemporaryObject(coverComponent,app), presenter=createTemporaryObject(presentationComponent,app)
            presenter.coverSurface=cover.videoSurface;presenter.foreground=false;presenter.coverVisible=true;presenter.usingGst=false
            tryCompare(media,"parent",cover.videoSurface)
            verify(media.visible && !gst.visible)
            compare(media.source,"unchanged-local-or-hls")
            presenter.ownerSurface=miniSurface
            presenter.foreground=true
            tryCompare(media,"parent",miniSurface)
            compare(media.source,"unchanged-local-or-hls")
            presenter.usingGst=true;presenter.foreground=false;presenter.coverVisible=false
            wait(850)
            verify(!gst.decoding)
            presenter.coverVisible=true
            tryCompare(gst,"parent",cover.videoSurface)
            verify(gst.decoding)
        }
        function test_cover_commands_and_audio_only_cover() {
            var cover=createTemporaryObject(coverComponent,app), presenter=createTemporaryObject(presentationComponent,app)
            toggleSpy.target=cover;stopSpy.target=cover;toggleSpy.clear();stopSpy.clear()
            var toggle=findChild(cover,"coverToggleAction"),stop=findChild(cover,"coverStopAction")
            verify(toggle && stop)
            toggle.triggered();stop.triggered()
            compare(toggleSpy.count,1);compare(stopSpy.count,1)
            presenter.coverSurface=cover.videoSurface;presenter.foreground=false;presenter.coverVisible=true;presenter.hasVideo=false
            verify(!presenter.coverActive)
            compare(presenter.targetSurface,pageSurface)
            compare(presenter.ownerSurface,pageSurface)
        }
    }
}
