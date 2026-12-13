pragma Singleton
import QtQuick 2.0

// Theme inputs for component geometry/render tests, not a Silica implementation.
QtObject {
    enum ColorScheme { LightOnDark, DarkOnLight }
    readonly property real paddingSmall: 10
    readonly property real iconSizeSmall: 32
    readonly property real iconSizeLarge: 64
    readonly property real iconSizeMedium: 48
    readonly property real itemSizeSmall: 64
    readonly property real itemSizeMedium: 88
    readonly property real itemSizeLarge: 112
    readonly property real paddingMedium: 16
    readonly property real paddingLarge: 24
    readonly property real horizontalPageMargin: 24
    readonly property real pixelRatio: 1
    readonly property real fontSizeExtraSmall: 20
    readonly property real fontSizeSmall: 24
    readonly property real fontSizeMedium: 30
    readonly property real fontSizeLarge: 40
    readonly property string fontFamily: "Sans Serif"
    readonly property color highlightColor: "#71b7dd"
    readonly property color secondaryColor: "#999999"
    readonly property color secondaryHighlightColor: "#99ccdd"
    readonly property color lightPrimaryColor: "white"
    readonly property color lightSecondaryColor: "#cccccc"
    readonly property color darkPrimaryColor: "#151515"
    readonly property color overlayBackgroundColor: "#202124"
    readonly property color primaryColor: "white"
    function rgba(value, opacity) { return Qt.rgba(value.r, value.g, value.b, opacity) }
}
