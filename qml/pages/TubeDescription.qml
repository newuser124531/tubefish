import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

Label {
    id: descriptionLabel
    property string description: ""
    property bool expanded: false
    signal externalLinkRequested(string url)
    text: Logic.descriptionHtml(description)
    textFormat: Text.StyledText
    wrapMode: Text.Wrap
    maximumLineCount: expanded ? 100000 : 5
    elide: expanded ? Text.ElideNone : Text.ElideRight
    font.pixelSize: Theme.fontSizeSmall * app.textScale
    color: Theme.secondaryColor
    linkColor: Theme.highlightColor
    onLinkActivated: { var url=Logic.descriptionLinkTarget(link); if(url)externalLinkRequested(url) }
}
