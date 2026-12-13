import QtQuick 2.0
import Sailfish.Silica 1.0

// Silica supplies native action icons and tints retained custom glyphs accurately.
Item {
    id: icon
    property string kind: "home"
    property color ink: Theme.primaryColor
    property color color: ink
    property bool originalArtwork: false
    readonly property bool serviceMark: kind === "youtube" || kind === "peertube"
    readonly property var nativeIcons: ({
        home:"icon-m-home", search:"icon-m-search", library:"icon-m-media",
        subscriptions:"icon-m-browser-notifications", channels:"icon-m-users", account:"icon-m-person",
        settings:"icon-m-setting", download:"icon-m-device-download", queue:"icon-m-media-playlists",
        playlist:"icon-m-media-playlists", history:"icon-m-history", refresh:"icon-m-refresh",
        save:"icon-m-favorite", share:"icon-m-share", play:"icon-m-play", pause:"icon-m-pause",
        close:"icon-m-close", check:"icon-m-accept", delete:"icon-m-delete",
        chevron:"icon-m-right", back:"icon-m-back", plus:"icon-m-add",
        link:"icon-m-link", external:"icon-m-link", copy:"icon-m-clipboard",
        next:"icon-m-next", info:"icon-m-about", audio:"icon-m-speaker",
        palette:"icon-m-ambience", shield:"icon-m-remote-security"
    })
    readonly property string nativeName: originalArtwork || serviceMark ? "" : (nativeIcons[kind] || "")
    width: Theme.iconSizeMedium * app.iconScale
    height: width
    readonly property int status: serviceMark ? serviceImage.status : monochrome.status
    property url source: serviceMark || kind === "grip" ? "" : nativeName ? "image://theme/" + nativeName : Qt.resolvedUrl("tube-icons/" + kind + "-light.png")

    Icon {
        id: monochrome
        anchors.fill: parent
        visible: !icon.serviceMark && icon.kind !== "grip"
        source: icon.source
        color: icon.color
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    // Service identity artwork has its own colours; monochrome tinting erases them.
    Image {
        id: serviceImage
        objectName: "serviceMark"
        anchors.fill: parent
        visible: icon.serviceMark
        source: visible ? Qt.resolvedUrl("tube-icons/" + icon.kind + "-light.png") : ""
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
    Column {
        objectName: "dragBars"
        anchors.centerIn: parent
        visible: icon.kind === "grip"
        spacing: Math.max(2 * Theme.pixelRatio, icon.width * 0.13)
        Repeater {
            model: 3
            Rectangle {
                width: icon.width * 0.67
                height: Math.max(2 * Theme.pixelRatio, icon.width * 0.055)
                radius: height / 2
                color: icon.ink
            }
        }
    }
}
