import QtQuick 2.0
import Sailfish.Silica 1.0

// Silica supplies native action icons and tints retained custom glyphs accurately.
Icon {
    property string kind: "home"
    property color ink: Theme.primaryColor
    readonly property var nativeIcons: ({
        home:"icon-m-home", search:"icon-m-search", library:"icon-m-media",
        subscriptions:"icon-m-favorite", channels:"icon-m-people", account:"icon-m-person",
        settings:"icon-m-setting", download:"icon-m-device-download", queue:"icon-m-media-playlists",
        playlist:"icon-m-media-playlists", history:"icon-m-history", refresh:"icon-m-refresh",
        save:"icon-m-favorite", share:"icon-m-share", play:"icon-m-play", pause:"icon-m-pause",
        close:"icon-m-close", check:"icon-m-accept", delete:"icon-m-delete",
        chevron:"icon-m-right", back:"icon-m-back", plus:"icon-m-add", more:"icon-m-menu",
        link:"icon-m-link", external:"icon-m-link", copy:"icon-m-clipboard",
        next:"icon-m-next", info:"icon-m-about", audio:"icon-m-speaker",
        palette:"icon-m-ambience", shield:"icon-m-remote-security"
    })
    readonly property string nativeName: nativeIcons[kind] || ""
    width: Theme.iconSizeMedium * app.iconScale
    height: width
    color: ink
    source: nativeName ? "image://theme/" + nativeName : Qt.resolvedUrl("tube-icons/" + kind + "-light.png")
    fillMode: Image.PreserveAspectFit
    smooth: true
}
