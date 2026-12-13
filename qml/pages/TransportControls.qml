// Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: qml/pages/TransportControls.qml.
import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic

// Player controls overlaid on the video, YouTube-style: a large centred play/pause and a
// thin scrubber pinned to the bottom edge, so the video stays visible instead of being
// covered by a tall bar. Fills the video surface; the page owns playback state and reacts
// to the signals. Shown/hidden (and faded) by the parent.
SilicaItem {
    id: root
    palette.colorScheme: Theme.LightOnDark
    palette.highlightColor: root.mediaAccent

    // One knob over the three overlay buttons (play/pause, gear, fullscreen). 1.5 after user
    // feedback that the drawn glyphs — especially fullscreen — were too small to hit reliably
    // (issue #4); everything else (bar height, label centering, menu placement) anchors to the
    // buttons and follows automatically.
    property real controlScale: 1.5
    // Video controls always sit on a dark scrim, independently of the ambience.
    readonly property color mediaInk: Theme.lightPrimaryColor
    readonly property color mediaMuted: Theme.lightSecondaryColor
    readonly property color mediaAccent: Theme.highlightColor.r*0.299 + Theme.highlightColor.g*0.587 + Theme.highlightColor.b*0.114 > 0.6
        ? Theme.highlightColor : Theme.lightPrimaryColor

    property int positionMs: 0
    property int durationMs: 0
    property bool isPlaying: false
    property real playbackRate: 1.0
    property bool speedEnabled: true
    property var chapters: []          // [{start,title}] seconds — ticks on the scrubber
    property string currentChapter: ""
    property bool fullscreen: false    // true when the page is in forced-landscape mode
    property var qualities: []         // [{itag,label,video_url}] highest-first
    property string currentQuality: "" // label of the track playing now
    property bool qualityEnabled: true // only when the switchable (GStreamer/DASH) path is live

    // ALL playback settings collapsed behind ONE ⚙ gear — Subtitles, Quality, Speed (Audio later) —
    // so nothing crowds the overlay or the SFOS back-gesture corner. A multi-level menu: a main
    // list, a per-setting drill-in, and (for captions) a further Translate drill-in.
    property var speeds: [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
    property bool playbackMenuOpen: false // parent reads this to hold the controls open
    property string playbackSection: ""   // "" main | "captions" | "translate" | "quality" | "speed"

    // Captions. tracks = the short real list (Off + manual + one ASR/lang); translations = the
    // big auto-translate set, demoted behind the "Translate…" drill-in so the menu never explodes.
    property var captionTracks: []          // [{lang,name,kind,url}]
    property var captionTranslations: []    // [{lang,name,url}]
    property string currentCaptionLang: ""  // lang of the active track ("" = off)
    property string captionFilter: ""       // live filter over the translate list

    // Audio (dub) tracks — only present on multi-language videos. One entry per language.
    property var audioTracks: []            // [{lang,name,is_original,itag,audio_url}]
    property string currentAudioItag: ""    // itag of the audio track playing now
    property bool audioEnabled: true        // only in dual-source mode (swappable audio branch)

    signal seekRequested(int ms)
    signal togglePlay()
    signal speedSelected(real rate)
    signal qualitySelected(var q)
    // Chosen audio track: an entry object {lang,name,itag,audio_url,...}.
    signal audioSelected(var a)
    // Chosen caption: a track object {lang,name,url,...}, or null for "Off".
    signal captionChosen(var track)
    signal toggleFullscreen()
    signal interacted()

    property bool captionAvailable: captionTracks.length > 0 || captionTranslations.length > 0
    // Only offer the Audio row when the video has a language CHOICE (dubs) AND we're in the
    // dual-source path whose audio branch can actually be swapped (not a muxed/HLS fallback).
    property bool audioAvailable: audioEnabled && audioTracks.length > 1

    // Display name of the audio track currently playing (matched by itag), for the Audio row.
    function currentAudioName() {
        return Logic.audioTrackName(root.audioTracks, root.currentAudioItag)
    }
    onPlaybackMenuOpenChanged: if (!playbackMenuOpen) root.playbackSection = ""   // reopen on main
    // Off the translate level, reset its filter + field so the search always reopens empty and in
    // sync with the (cleared) filter.
    onPlaybackSectionChanged: if (playbackSection !== "translate") {
        root.captionFilter = ""
        captionSearch.text = ""
    }

    // Translations matching the live filter (by display name or language code). Referenced from
    // the Repeater's model so it re-runs whenever the filter or the translation set changes.
    function filteredTranslations() {
        return Logic.filterTranslations(root.captionTranslations, root.captionFilter)
    }

    // Bundled raster glyphs survive scene-graph resets.
    Rectangle {
        id: playDisc
        anchors.centerIn: parent
        width: Math.round(Theme.itemSizeMedium * root.controlScale)
        height: width
        radius: width / 2
        color: Theme.rgba(Theme.darkPrimaryColor,0.65)

        TubeNavIcon {
            highlightColor: root.mediaAccent
            anchors.centerIn: parent
            width: parent.width * 0.40
            ink: root.mediaInk
            kind: root.isPlaying ? "pause" : "play"
        }
    }
    BackgroundItem {
        anchors.fill: playDisc
        onClicked: {
            root.togglePlay()
            root.interacted()
        }
    }

    // Settings GEAR in the TOP-RIGHT corner — opposite the bottom-right fullscreen button so the
    // two aren't fat-fingered. Collapses Quality + Speed (later Audio) into one uncluttered button;
    // tapping opens the playback menu.
    Rectangle {
        id: gearButton
        visible: (root.qualityEnabled && root.qualities.length > 0) || root.speedEnabled
                 || root.captionAvailable || root.audioAvailable
        anchors {
            right: parent.right; top: parent.top
            rightMargin: Theme.horizontalPageMargin; topMargin: Theme.paddingMedium
        }
        radius: Theme.paddingSmall
        color: root.playbackMenuOpen ? Theme.rgba(Theme.darkPrimaryColor,0.88) : Theme.rgba(Theme.darkPrimaryColor,0.78)
        width: Math.max(Theme.itemSizeSmall, gearGlyph.width + 2 * Theme.paddingMedium)
        height: Math.max(Theme.itemSizeSmall, gearGlyph.width + 2 * Theme.paddingMedium)
        // Bundled gear, independent of the installed ambience icon pack.
        TubeNavIcon {
            highlightColor: root.mediaAccent
            id: gearGlyph
            anchors.centerIn: parent
            width: Theme.iconSizeSmall * 0.85 * root.controlScale
            ink: root.mediaInk
            kind: "settings"
        }
        BackgroundItem {
            anchors.fill: parent
            anchors.topMargin: -Theme.paddingSmall
            anchors.bottomMargin: -Theme.paddingSmall
            anchors.rightMargin: -Theme.paddingSmall
            onClicked: {
                root.playbackMenuOpen = !root.playbackMenuOpen
                root.interacted()
            }
        }
    }

    Rectangle {
        id:ccButton
        anchors { right:gearButton.left; rightMargin:Theme.paddingSmall; verticalCenter:gearButton.verticalCenter }
        width:gearButton.width; height:gearButton.height; radius:Theme.paddingSmall
        color:root.currentCaptionLang ? Theme.rgba(Theme.lightPrimaryColor,0.86) : Theme.rgba(Theme.darkPrimaryColor,0.78)
        opacity:root.captionAvailable ? 1 : 0.45
        Label { anchors.centerIn:parent; text:"CC"; font.pixelSize:Theme.fontSizeSmall * app.textScale; font.weight:Font.DemiBold; color:root.currentCaptionLang ? Theme.darkPrimaryColor : root.mediaInk }
        BackgroundItem { anchors.fill:parent; enabled:root.captionAvailable; Accessible.name:qsTr("Captions"); onClicked:{
            if(root.currentCaptionLang)root.captionChosen(null)
            else { root.playbackMenuOpen=true; root.playbackSection="captions" }
            root.interacted()
        } }
    }

    // --- thin scrubber pinned to the bottom, over a subtle gradient scrim ---
    Item {
        id: bar
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: fsButton.height + seekSlider.height + Theme.paddingSmall

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 1.0; color: Theme.rgba(Theme.darkPrimaryColor,0.88) }
            }
        }

        // Top row: time (left) · current chapter (centre) · fullscreen (right).
        Label {
            id: timeLabel
            anchors {
                left: parent.left; leftMargin: Theme.horizontalPageMargin
                verticalCenter: fsButton.verticalCenter
            }
            text: root.fmt(root.positionMs) + " / " + root.fmt(root.durationMs)
            font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            color: root.mediaInk
        }

        Label {
            id: chapterLabel
            visible: text.length > 0
            anchors {
                left: timeLabel.right; leftMargin: Theme.paddingMedium
                right: fsButton.left; rightMargin: Theme.paddingMedium
                verticalCenter: fsButton.verticalCenter
            }
            text: root.currentChapter
            truncationMode: TruncationMode.Fade
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Math.round(Theme.fontSizeExtraSmall * app.textScale * 0.85)
            color: root.mediaMuted
        }

        // Fullscreen toggle: drawn corner brackets (outward = enter, inward = exit), so no
        // dependence on a theme icon that may not exist.
        Item {
            id: fsButton
            width: Math.round(Theme.iconSizeSmall * root.controlScale)
            height: width
            anchors {
                right: parent.right; rightMargin: Theme.horizontalPageMargin
                top: parent.top; topMargin: Theme.paddingSmall / 2
            }
            TubeNavIcon {
            highlightColor: root.mediaAccent
                anchors.centerIn: parent
                width: parent.width * 0.72
                ink: root.mediaInk
                kind: root.fullscreen ? "minimise" : "fullscreen"
            }
            // Grow the tap target up and to the sides, but NOT down — the seek slider sits just
            // below, and a hit area that reached into it would steal taps meant for the scrubber.
            BackgroundItem {
                anchors.fill: parent
                anchors.topMargin: -Theme.paddingMedium
                anchors.leftMargin: -Theme.paddingMedium
                anchors.rightMargin: -Theme.paddingSmall
                onClicked: { root.toggleFullscreen(); root.interacted() }
            }
        }

        Slider {
            id: seekSlider
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            leftMargin: Theme.horizontalPageMargin
            rightMargin: Theme.horizontalPageMargin
            minimumValue: 0
            maximumValue: Math.max(1, root.durationMs)
            handleVisible: true
            onReleased: {
                root.seekRequested(Math.round(seekSlider.value))
                root.interacted()
            }
        }

        // Chapter-boundary ticks on the scrubber track.
        Repeater {
            model: (root.chapters.length > 1 && root.durationMs > 0) ? root.chapters : 0
            Rectangle {
                width: 2
                height: Theme.paddingSmall
                radius: 1
                color: root.mediaInk
                x: Theme.horizontalPageMargin - width / 2
                   + (modelData.start * 1000 / root.durationMs)
                     * (bar.width - 2 * Theme.horizontalPageMargin)
                y: seekSlider.y + seekSlider.height / 2 - height / 2
            }
        }

        // Follow playback except while dragging (see the portrait-controls note in git
        // history): assigning on the tick, not a value-binding, so the released value
        // survives for onReleased.
        Connections {
            target: root
            onPositionMsChanged: if (!seekSlider.down) seekSlider.value = root.positionMs
        }
    }

    // Playback menu — the gear's two-tier sheet. Level 1: Quality / Speed rows (each with its
    // current value + a chevron). Level 2: the drill-in list for the chosen setting. A full-surface
    // scrim dims the video and swallows the outside tap that closes it.
    Item {
        id: playbackMenu
        anchors.fill: parent
        visible: root.playbackMenuOpen

        MouseArea {                                  // scrim: tap outside to dismiss
            anchors.fill: parent
            onClicked: { root.playbackMenuOpen = false; root.interacted() }
        }
        Rectangle { anchors.fill: parent; color: Theme.rgba(Theme.darkPrimaryColor,0.35) }

        Rectangle {
            id: playbackPanel
            // gearButton is an uncle (under root, not this menu), so anchor to the right edge and
            // drop the panel under the gear with a plain y binding (bindings may reference any id).
            anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin }
            y: gearButton.y + gearButton.height + Theme.paddingSmall
            radius: Theme.paddingSmall
            color: Theme.rgba(Theme.darkPrimaryColor,0.96)
            width: Math.min(root.width - 2 * Theme.horizontalPageMargin, root.width * 0.52)
            // Main list sizes to content; a drill-in list fills the room below the gear so a long
            // resolution/speed list scrolls inside the panel (in portrait the video is a strip).
            height: root.playbackSection === ""
                    ? Math.min(mainCol.height + 2 * Theme.paddingSmall,
                               root.height - y - Theme.paddingMedium)
                    : root.height - y - Theme.paddingMedium
            clip: true

            // --- Level 1: Subtitles / Quality / Speed rows (scrolls if all three don't fit) ---
            SilicaFlickable {
                visible: root.playbackSection === ""
                anchors.fill: parent
                anchors.topMargin: Theme.paddingSmall
                anchors.bottomMargin: Theme.paddingSmall
                contentHeight: mainCol.height
                Column {
                    id: mainCol
                    width: playbackPanel.width
                Rectangle {                              // Subtitles row
                    visible: root.captionAvailable
                    width: mainCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: cRow.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("Subtitles"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    Label {
                        anchors { right: cChev.left; rightMargin: Theme.paddingSmall
                                  verticalCenter: parent.verticalCenter }
                        // "Off", or the active base-language code (EN, PT…).
                        text: root.currentCaptionLang.length > 0
                              ? root.currentCaptionLang.split("-")[0].toUpperCase() : qsTr("Off")
                        font.pixelSize: Theme.fontSizeSmall * app.textScale
                        color: root.currentCaptionLang.length > 0 ? root.mediaAccent : root.mediaMuted
                    }
                    Label { id: cChev
                        anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: "›"; font.pixelSize: Theme.fontSizeLarge * app.textScale; color: root.mediaMuted }
                    BackgroundItem { id: cRow; anchors.fill: parent
                        onClicked: { root.playbackSection = "captions"; root.interacted() } }
                }
                Rectangle {                              // Audio row (dubbed videos only)
                    visible: root.audioAvailable
                    width: mainCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: aRow.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("Audio"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    Label {
                        anchors { right: aChev.left; rightMargin: Theme.paddingSmall
                                  verticalCenter: parent.verticalCenter
                                  left: parent.left; leftMargin: root.width * 0.28 }
                        text: root.currentAudioName()
                        truncationMode: TruncationMode.Fade; horizontalAlignment: Text.AlignRight
                        font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaAccent
                    }
                    Label { id: aChev
                        anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: "›"; font.pixelSize: Theme.fontSizeLarge * app.textScale; color: root.mediaMuted }
                    BackgroundItem { id: aRow; anchors.fill: parent
                        onClicked: { root.playbackSection = "audio"; root.interacted() } }
                }
                Rectangle {                              // Quality row
                    visible: root.qualityEnabled && root.qualities.length > 0
                    width: mainCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: qRow.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("Quality"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    Label {
                        anchors { right: qChev.left; rightMargin: Theme.paddingSmall
                                  verticalCenter: parent.verticalCenter }
                        text: root.currentQuality.length > 0 ? root.currentQuality : qsTr("Auto")
                        font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaAccent
                    }
                    Label { id: qChev
                        anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: "›"; font.pixelSize: Theme.fontSizeLarge * app.textScale; color: root.mediaMuted }
                    BackgroundItem { id: qRow; anchors.fill: parent
                        onClicked: { root.playbackSection = "quality"; root.interacted() } }
                }
                Rectangle {                              // Speed row
                    visible: root.speedEnabled
                    width: mainCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: sRow.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("Speed"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    Label {
                        anchors { right: sChev.left; rightMargin: Theme.paddingSmall
                                  verticalCenter: parent.verticalCenter }
                        text: root.fmtRate(root.playbackRate)
                        font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaAccent
                    }
                    Label { id: sChev
                        anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin
                                  verticalCenter: parent.verticalCenter }
                        text: "›"; font.pixelSize: Theme.fontSizeLarge * app.textScale; color: root.mediaMuted }
                    BackgroundItem { id: sRow; anchors.fill: parent
                        onClicked: { root.playbackSection = "speed"; root.interacted() } }
                }
                }
                VerticalScrollDecorator {}
            }

            // --- Level 2: Quality list ---
            Item {
                visible: root.playbackSection === "quality"
                anchors.fill: parent
                Rectangle {
                    id: qBack
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: qBackArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.paddingMedium
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("‹  Quality"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    BackgroundItem { id: qBackArea; anchors.fill: parent
                        onClicked: { root.playbackSection = ""; root.interacted() } }
                }
                SilicaFlickable {
                    anchors { left: parent.left; right: parent.right
                              top: qBack.bottom; bottom: parent.bottom }
                    clip: true
                    contentHeight: qCol.height
                    Column {
                        id: qCol
                        width: parent.width
                        Repeater {
                            model: root.qualities
                            delegate: Rectangle {
                                width: qCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                                color: qItemArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                                Label {
                                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                              verticalCenter: parent.verticalCenter }
                                    text: modelData.label
                                    font.pixelSize: Theme.fontSizeSmall * app.textScale
                                    font.bold: modelData.label === root.currentQuality
                                    color: modelData.label === root.currentQuality
                                           ? root.mediaAccent : root.mediaInk
                                }
                                BackgroundItem { id: qItemArea; anchors.fill: parent
                                    onClicked: { root.playbackMenuOpen = false
                                                 root.qualitySelected(modelData); root.interacted() } }
                            }
                        }
                    }
                    VerticalScrollDecorator {}
                }
            }

            // --- Level 2: Audio (dub) list ---
            Item {
                visible: root.playbackSection === "audio"
                anchors.fill: parent
                Rectangle {
                    id: aBack
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: aBackArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.paddingMedium
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("‹  Audio"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    BackgroundItem { id: aBackArea; anchors.fill: parent
                        onClicked: { root.playbackSection = ""; root.interacted() } }
                }
                SilicaFlickable {
                    anchors { left: parent.left; right: parent.right
                              top: aBack.bottom; bottom: parent.bottom }
                    clip: true
                    contentHeight: aCol.height
                    Column {
                        id: aCol
                        width: parent.width
                        Repeater {
                            model: root.audioTracks
                            delegate: Rectangle {
                                width: aCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                                color: aItemArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                                Label {
                                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                              right: parent.right; rightMargin: Theme.horizontalPageMargin
                                              verticalCenter: parent.verticalCenter }
                                    text: modelData.name + (modelData.is_original ? qsTr("  (original)") : "")
                                    truncationMode: TruncationMode.Fade
                                    font.pixelSize: Theme.fontSizeSmall * app.textScale
                                    font.bold: modelData.itag === root.currentAudioItag
                                    color: modelData.itag === root.currentAudioItag
                                           ? root.mediaAccent : root.mediaInk
                                }
                                BackgroundItem { id: aItemArea; anchors.fill: parent
                                    onClicked: { root.playbackMenuOpen = false
                                                 root.audioSelected(modelData); root.interacted() } }
                            }
                        }
                    }
                    VerticalScrollDecorator {}
                }
            }

            // --- Level 2: Speed list ---
            Item {
                visible: root.playbackSection === "speed"
                anchors.fill: parent
                Rectangle {
                    id: sBack
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: sBackArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.paddingMedium
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("‹  Speed"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    BackgroundItem { id: sBackArea; anchors.fill: parent
                        onClicked: { root.playbackSection = ""; root.interacted() } }
                }
                SilicaFlickable {
                    anchors { left: parent.left; right: parent.right
                              top: sBack.bottom; bottom: parent.bottom }
                    clip: true
                    contentHeight: sCol.height
                    Column {
                        id: sCol
                        width: parent.width
                        Repeater {
                            model: root.speeds
                            delegate: Rectangle {
                                width: sCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                                color: sItemArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                                Label {
                                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                              verticalCenter: parent.verticalCenter }
                                    text: root.fmtRate(modelData) + (modelData === 1.0 ? qsTr("  (Normal)") : "")
                                    font.pixelSize: Theme.fontSizeSmall * app.textScale
                                    font.bold: modelData === root.playbackRate
                                    color: modelData === root.playbackRate
                                           ? root.mediaAccent : root.mediaInk
                                }
                                BackgroundItem { id: sItemArea; anchors.fill: parent
                                    onClicked: { root.playbackMenuOpen = false
                                                 root.speedSelected(modelData); root.interacted() } }
                            }
                        }
                    }
                    VerticalScrollDecorator {}
                }
            }

            // --- Level 2: Subtitles — Off + real tracks + a Translate… drill-in ---
            Item {
                visible: root.playbackSection === "captions"
                anchors.fill: parent
                Rectangle {
                    id: capBack
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: capBackArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.paddingMedium
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("‹  Subtitles"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    BackgroundItem { id: capBackArea; anchors.fill: parent
                        onClicked: { root.playbackSection = ""; root.interacted() } }
                }
                SilicaFlickable {
                    anchors { left: parent.left; right: parent.right
                              top: capBack.bottom; bottom: parent.bottom }
                    clip: true
                    contentHeight: capCol.height
                    Column {
                        id: capCol
                        width: parent.width
                        Rectangle {                          // Off
                            width: capCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                            color: capOffArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                            Label {
                                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                          verticalCenter: parent.verticalCenter }
                                text: qsTr("Off"); font.pixelSize: Theme.fontSizeSmall * app.textScale
                                font.bold: root.currentCaptionLang === ""
                                color: root.currentCaptionLang === "" ? root.mediaAccent : root.mediaInk
                            }
                            BackgroundItem { id: capOffArea; anchors.fill: parent
                                onClicked: { root.playbackMenuOpen = false
                                             root.captionChosen(null); root.interacted() } }
                        }
                        Repeater {                           // manual + one ASR per language
                            model: root.captionTracks
                            delegate: Rectangle {
                                width: capCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                                color: capTrackArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                                Label {
                                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                              right: parent.right; rightMargin: Theme.paddingMedium
                                              verticalCenter: parent.verticalCenter }
                                    truncationMode: TruncationMode.Fade
                                    text: modelData.name + (modelData.kind === "asr"
                                          && modelData.name.toLowerCase().indexOf("auto") < 0
                                          ? qsTr("  ·  auto") : "")
                                    font.pixelSize: Theme.fontSizeSmall * app.textScale
                                    font.bold: modelData.lang === root.currentCaptionLang
                                    color: modelData.lang === root.currentCaptionLang
                                           ? root.mediaAccent : root.mediaInk
                                }
                                BackgroundItem { id: capTrackArea; anchors.fill: parent
                                    onClicked: { root.playbackMenuOpen = false
                                                 root.captionChosen(modelData); root.interacted() } }
                            }
                        }
                        Rectangle {                          // Translate… drill-in
                            visible: root.captionTranslations.length > 0
                            width: capCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                            color: capTrArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                            Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top }
                                        height: 1; color: Theme.rgba(Theme.lightPrimaryColor,0.13) }
                            Label {
                                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                          verticalCenter: parent.verticalCenter }
                                text: qsTr("Translate…"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                            }
                            Label {
                                anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin
                                          verticalCenter: parent.verticalCenter }
                                text: "›"; font.pixelSize: Theme.fontSizeLarge * app.textScale; color: root.mediaMuted }
                            BackgroundItem { id: capTrArea; anchors.fill: parent
                                onClicked: { root.playbackSection = "translate"; root.interacted() } }
                        }
                    }
                    VerticalScrollDecorator {}
                }
            }

            // --- Level 3: Translate — a filtered search over the ~100 auto-translations ---
            Item {
                visible: root.playbackSection === "translate"
                anchors.fill: parent
                Rectangle {
                    id: trBack
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                    color: trBackArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                    Label {
                        anchors { left: parent.left; leftMargin: Theme.paddingMedium
                                  verticalCenter: parent.verticalCenter }
                        text: qsTr("‹  Translate to"); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: root.mediaInk
                    }
                    BackgroundItem { id: trBackArea; anchors.fill: parent
                        onClicked: { root.playbackSection = "captions"; root.interacted() } }
                }
                SearchField {
                    id: captionSearch
                    anchors { left: parent.left; right: parent.right; top: trBack.bottom }
                    placeholderText: qsTr("Language")
                    onTextChanged: root.captionFilter = text
                }
                SilicaFlickable {
                    anchors { left: parent.left; right: parent.right
                              top: captionSearch.bottom; bottom: parent.bottom }
                    clip: true
                    contentHeight: trCol.height
                    Column {
                        id: trCol
                        width: parent.width
                        Repeater {
                            model: root.filteredTranslations()
                            delegate: Rectangle {
                                width: trCol.width; height: Math.max(Theme.itemSizeSmall, Theme.fontSizeSmall * app.textScale + 2*Theme.paddingSmall)
                                color: trItemArea.highlighted ? Theme.rgba(Theme.lightPrimaryColor,0.20) : "transparent"
                                Label {
                                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin
                                              right: parent.right; rightMargin: Theme.paddingMedium
                                              verticalCenter: parent.verticalCenter }
                                    truncationMode: TruncationMode.Fade
                                    text: modelData.name
                                    font.pixelSize: Theme.fontSizeSmall * app.textScale
                                    font.bold: modelData.lang === root.currentCaptionLang
                                    color: modelData.lang === root.currentCaptionLang
                                           ? root.mediaAccent : root.mediaInk
                                }
                                BackgroundItem { id: trItemArea; anchors.fill: parent
                                    onClicked: { root.playbackMenuOpen = false
                                                 root.captionChosen(modelData); root.interacted() } }
                            }
                        }
                    }
                    VerticalScrollDecorator {}
                }
            }
        }
    }


    function fmt(ms) { return Logic.fmtClock(ms) }
    function fmtRate(r) { return Logic.fmtRate(r) }       // "1×", "1.25×", "0.5×"
}
