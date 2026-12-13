import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages

Item {
    id:app
    width:640; height:480
    property real textScale:1
    Component {
        id:descriptionComponent
        Pages.TubeDescription { width:600; expanded:true; description:"Read https://example.org/page?one=1&two=2 for more.\nSecond line." }
    }
    SignalSpy { id:linkSpy; signalName:"externalLinkRequested" }
    TestCase {
        name:"DescriptionLinks"
        when:windowShown
        function test_web_anchor_is_underlined_and_activates_the_external_action() {
            var description=createTemporaryObject(descriptionComponent,app)
            verify(description!==null)
            linkSpy.target=description;linkSpy.clear()
            verify(description.text.indexOf("<u>https://example.org/")>=0)
            var clicked=false
            for(var y=2;y<description.height&&!clicked;y+=2)for(var x=2;x<description.width&&!clicked;x+=2) {
                if(description.linkAt(x,y).length) { mouseClick(description,x,y);clicked=true }
            }
            verify(clicked)
            compare(linkSpy.count,1)
            compare(linkSpy.signalArguments[0][0],"https://example.org/page?one=1&two=2")
            compare(description.color,Theme.secondaryColor)
            compare(description.linkColor,Theme.highlightColor)
        }
        function test_untrusted_markup_is_text_and_collapsed_description_can_expand() {
            var description=createTemporaryObject(descriptionComponent,app,{expanded:false,description:'<b>Markup</b>\n1\n2\n3\n4\n5\n6\nhttps://example.org'})
            verify(description!==null)
            verify(description.text.indexOf("&lt;b&gt;")>=0)
            compare(description.maximumLineCount,5)
            var smallHeight=description.height
            description.expanded=true;wait(1)
            verify(description.height>smallHeight)
            verify(!description.truncated)
        }
    }
}
