import QtQuick 2.0
import Sailfish.Silica 1.0
import "../IconDefinitions.js" as Icons

Item {
    id: icon
    property string kind: "home"
    property string iconStyle: typeof app !== "undefined" && app.iconStyle ? app.iconStyle : "sailfish"
    property bool active: false
    property bool highlighted: false
    property color ink: Theme.primaryColor
    property color highlightColor: Theme.highlightColor
    property color color: definition.foreground ? Theme.primaryColor : highlighted ? highlightColor : ink
    readonly property var definition: Icons.definition(kind, iconStyle, active)
    readonly property string nativeName: definition.native || ""
    readonly property bool serviceMark: definition.brand === true
    readonly property bool hasGlyph: !definition.hidden
    readonly property int status: serviceMark ? serviceImage.status : monochrome.status
    property url source: nativeName ? "image://theme/"+nativeName
        : definition.artwork && !serviceMark ? Qt.resolvedUrl("tube-icons/"+definition.artwork+"-light.png") : ""
    width: definition.bars ? Theme.iconSizeSmall*0.65 : Theme.iconSizeMedium*app.iconScale
    height: width

    Icon {
        id: monochrome
        objectName: "monochromeGlyph"
        anchors.centerIn: parent
        width: parent.width*(icon.definition.scale || 1)
        height: parent.height*(icon.definition.scale || 1)
        visible: !icon.serviceMark && !!icon.source
        source: icon.source
        sourceSize: Qt.size(Math.max(1,Math.ceil(width)),Math.max(1,Math.ceil(height)))
        color: icon.color
        highlightColor: icon.highlightColor
        highlighted: false
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
    // Provider identity marks retain their own colours in both icon styles.
    Image {
        id: serviceImage
        objectName: "serviceMark"
        anchors.fill: parent
        visible: icon.serviceMark
        source: visible ? Qt.resolvedUrl("tube-icons/"+icon.definition.artwork+"-light.png") : ""
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
    Text {
        objectName: "textGlyph"
        anchors.fill: parent
        visible: !!icon.definition.text
        text: icon.definition.text || ""
        color: icon.color
        font.family: Theme.fontFamily
        font.weight: Font.Medium
        font.pixelSize: Math.min(height*0.85,Theme.fontSizeSmall*app.textScale)
        minimumPixelSize: Math.max(1,Math.floor(height * 0.35))
        fontSizeMode: Text.Fit
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
    }
    Column {
        objectName: "dragBars"
        anchors.centerIn: parent
        visible: icon.definition.bars === true
        spacing: Math.max(2*Theme.pixelRatio, icon.width*0.18)
        Repeater {
            model: 3
            Rectangle {
                width: icon.width * 0.90
                height: Math.max(Theme.pixelRatio,icon.width*0.075)
                radius: height/2
                color: icon.color
            }
        }
    }
}
