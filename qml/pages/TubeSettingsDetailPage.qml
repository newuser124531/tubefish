import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic
import Sailfish.Pickers 1.0

// App settings — playback and content preferences. Third-party tool management (yt-dlp, ffmpeg,
// PO-token provider) lives on its own Providers page, reached from Home → More → Providers.
TubePage {
    id: page
    allowedOrientations: Orientation.All

    property string section: "playback"
    property bool hideDock: true   // hide the now-playing dock / resume bar over Settings
    property string dlError: ""   // last download-folder error (e.g. not writable), shown inline

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: col.height + Theme.paddingLarge

        Column {
            id: col
            width: parent.width
            spacing: Theme.paddingMedium

            TubeHeader { title: ({privacy:qsTr("Privacy"),playback:qsTr("Playback"),quality:qsTr("Video quality"),captions:qsTr("Captions"),gestures:qsTr("Gestures"),downloads:qsTr("Downloads"),appearance:qsTr("Appearance"),links:qsTr("Links"),web:qsTr("Web protection"),about:qsTr("About and tools")})[page.section] || qsTr("Settings") }

            Column { width:parent.width; spacing:Theme.paddingSmall; visible:page.section === "privacy"
            SectionHeader { text: qsTr("Privacy") }
            TubeToggle {
                text: qsTr("Private viewing session")
                description: qsTr("No local viewing history or account use.")
                checked: app.backend.privateSession
                enabled: !app.backend.accountBusy && !app.vaultBusy
                onClicked: { app.backend.setPrivateSession(!app.backend.privateSession); if (app.backend.privateSession && !app.bgAudioActive) app.lastVideo = null }
            }
            TubeToggle {
                text: qsTr("Online search suggestions")
                description: qsTr("Send partial queries to YouTube.")
                checked: app.backend.searchSuggestions
                onClicked: { app.backend.searchSuggestions = !app.backend.searchSuggestions; app.backend.setSetting("search_suggestions", app.backend.searchSuggestions) }
            }
            ValueButton { label: qsTr("SponsorBlock"); value: app.backend.sponsorBlock ? qsTr("On") : qsTr("Off"); onClicked: pageStack.push(Qt.resolvedUrl("SponsorBlockPage.qml")) }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"web-protection"; title:qsTr("Web protection"); subtitle:qsTr("Sign-in browser protection"); onClicked:pageStack.push(Qt.resolvedUrl("TubeSettingsDetailPage.qml"),{section:"web"}) }
            SectionHeader { text: qsTr("Content") }

            TubeToggle {
                text: qsTr("Hide Shorts")
                description: qsTr("Exclude Shorts from lists")
                checked: app.backend.hideShorts
                onClicked: app.backend.setHideShorts(!app.backend.hideShorts)
            }

            TubeToggle {
                text: qsTr("Hide watched videos")
                description: qsTr("Exclude watched videos from feeds and channels.")
                checked: app.backend.hideWatched
                onClicked: app.backend.setHideWatched(!app.backend.hideWatched)
            }

            Slider {
                id: historySlider
                width: parent.width
                minimumValue: 100
                maximumValue: 2000
                stepSize: 100
                value: app.backend.historyLimit
                label: qsTr("Watch-history limit")
                valueText: qsTr("%n video(s)", "", value)
                onReleased: {
                    app.backend.setHistoryLimit(value)
                    value = Qt.binding(function() { return app.backend.historyLimit })
                }
            }



            }
            Column { width:parent.width; spacing:Theme.paddingSmall; visible:page.section === "playback"
            SectionHeader { text: qsTr("Playback") }

            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"quality"; title:qsTr("Quality"); subtitle:app.backend.defaultQuality==="0" ? qsTr("Best available") : app.backend.defaultQuality+"p"; onClicked:pageStack.push(Qt.resolvedUrl("TubeSettingsDetailPage.qml"),{section:"quality"}) }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"captions"; title:qsTr("Captions"); subtitle:app.backend.captionLang || qsTr("Off"); onClicked:pageStack.push(Qt.resolvedUrl("TubeSettingsDetailPage.qml"),{section:"captions"}) }
            TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"gestures"; title:qsTr("Gestures"); subtitle:qsTr("Double-tap seek"); onClicked:pageStack.push(Qt.resolvedUrl("TubeSettingsDetailPage.qml"),{section:"gestures"}) }
            TubeToggle { text:qsTr("Autoplay next queued video"); checked:app.backend.queueAutoplay; enabled:app.backend.settingsLoaded && !app.backend.interfaceSaving; onClicked:app.backend.interfacePreference("queue_autoplay",!checked) }

            TubeToggle {
                text: qsTr("Hardware video decoding")
                description: qsTr("Experimental; applies to the next video.")
                checked: app.backend.hwDecode
                onClicked: app.backend.setHwDecode(!app.backend.hwDecode)
            }

            TubeToggle {
                text: qsTr("Portrait fullscreen")
                description: qsTr("Keep fullscreen video in portrait.")
                checked: app.backend.portraitFullscreen
                onClicked: app.backend.setPortraitFullscreen(!app.backend.portraitFullscreen)
            }

            ValueButton {
                label: qsTr("Equalizer")
                value: app.backend.eqEnabled ? qsTr("On") : qsTr("Off")
                onClicked: pageStack.push(Qt.resolvedUrl("EqualizerPage.qml"))
            }

            Slider {
                id: boostSlider
                width: parent.width
                minimumValue: 100
                maximumValue: 500
                stepSize: 10
                value: Math.round(app.backend.boostGain * 100)
                label: qsTr("Volume boost")
                valueText: value + "%"
                // Live preview while dragging; persist + re-bind on release.
                onValueChanged: if (app.activePlayer) app.activePlayer.setBoost(value / 100)
                onReleased: {
                    app.backend.setBoostGain(value / 100)
                    value = Qt.binding(function() { return Math.round(app.backend.boostGain * 100) })
                }
            }



            }
            Column {
                width:parent.width; spacing:Theme.paddingSmall; visible:page.section==="quality"
                Label { x:Theme.horizontalPageMargin; text:qsTr("Preferred resolution"); color:app.textInk; font.weight:Font.Medium }
                Repeater {
                    model:["1080","720","480","360","0"]
                    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:app.backend.defaultQuality===modelData ? "check" : "play"; title:modelData==="0" ? qsTr("Best available") : modelData+"p"; onClicked:app.backend.setDefaultQuality(modelData) }
                }
            }
            Column {
                width:parent.width; spacing:Theme.paddingSmall; visible:page.section==="captions"
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:app.backend.captionLang ? "captions" : "check"; title:qsTr("Off by default"); onClicked:app.backend.setCaptionLang("") }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; wrapMode:Text.Wrap; color:app.textMuted; text:qsTr("Choose a preferred language. Captions appear when a matching track is available."); font.pixelSize:Theme.fontSizeSmall * app.textScale }
                Repeater {
                    model:[{name:qsTr("English"),key:"en"},{name:qsTr("Portuguese"),key:"pt"},{name:qsTr("Spanish"),key:"es"},{name:qsTr("French"),key:"fr"},{name:qsTr("German"),key:"de"}]
                    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:app.backend.captionLang===modelData.key ? "check" : "captions"; title:modelData.name; onClicked:app.backend.setCaptionLang(modelData.key) }
                }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; wrapMode:Text.Wrap; color:app.textMuted; text:qsTr("Other languages can be selected in the video player."); font.pixelSize:Theme.fontSizeExtraSmall * app.textScale }
            }
            Column {
                width:parent.width; spacing:Theme.paddingSmall; visible:page.section==="gestures"
                Rectangle {
                    x:Theme.horizontalPageMargin; width:parent.width-2*x; height:width*9/16; radius:Theme.paddingMedium; color:app.uiCanvas
                    Row { anchors.fill:parent; Repeater { model:[{label:"−10 s",glyph:"back"},{label:"+10 s",glyph:"play"}]; Column { width:parent.width/2; anchors.verticalCenter:parent.verticalCenter; spacing:Theme.paddingSmall; TubeNavIcon { anchors.horizontalCenter:parent.horizontalCenter; kind:modelData.glyph; width:Theme.iconSizeLarge; ink:app.uiInk } Label { anchors.horizontalCenter:parent.horizontalCenter; text:modelData.label; color:app.uiInk; font.pixelSize:Theme.fontSizeMedium * app.textScale } } } }
                }
                TubeToggle { text:qsTr("Double-tap to seek"); description:qsTr("Tap either side twice to skip 10 seconds."); checked:app.backend.doubleTapSeek; enabled:app.backend.settingsLoaded && !app.backend.interfaceSaving; onClicked:app.backend.interfacePreference("double_tap_seek",!checked) }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; wrapMode:Text.Wrap; color:app.textMuted; font.pixelSize:Theme.fontSizeSmall * app.textScale; text:qsTr("System edge gestures are unchanged.") }
            }
            Column { width:parent.width; spacing:Theme.paddingSmall; visible:page.section === "downloads"
            SectionHeader { text: qsTr("Downloads") }

            ValueButton {
                label: qsTr("Folder")
                value: app.backend.downloadDir ? app.backend.downloadDir : qsTr("App folder (default)")
                onClicked: pageStack.animatorPush(folderPickerPage)
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                text: page.dlError.length > 0
                      ? page.dlError
                      : (app.backend.downloadDir
                         ? qsTr("Videos are saved here. Tap Folder to change it.")
                         : qsTr("Videos are saved in the app's own private folder by default — pick a "
                           + "folder like Videos or an SD card to find them in the file manager."))
                color: page.dlError.length > 0 ? Theme.errorColor : Theme.secondaryColor
                font.pixelSize: Theme.fontSizeExtraSmall * app.textScale
            }

            Button {
                visible: app.backend.downloadDir.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Reset to app folder")
                onClicked: app.backend.setDownloadDir("", function(r) { page.dlError = "" })
            }
            }
            Column {
                width:parent.width; spacing:Theme.paddingSmall; visible:page.section==="appearance"
                Rectangle {
                    x:Theme.horizontalPageMargin; width:parent.width-2*x; height:preview.height+2*Theme.paddingMedium
                    radius:Theme.paddingMedium; color:app.surface(false)
                    Column {
                        id:preview; x:Theme.paddingMedium; width:parent.width-2*x; y:Theme.paddingMedium; spacing:Theme.paddingSmall
                        TubeVideoMetadata { width:parent.width; headline:qsTr("Your ambience"); byline:app.editorial ? qsTr("Plain surface preview") : qsTr("Ambience preview"); details:qsTr("Titles, metadata and controls") }
                        Label { width:parent.width; wrapMode:Text.Wrap; color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale; text:qsTr("Density %1% · Text %2% · Icons %3%").arg(Math.round(app.densityScale*100)).arg(Math.round(app.textScale*100)).arg(Math.round(app.iconScale*100)) }
                        Row { spacing:Theme.paddingSmall; TubeButton { glyph:"play"; text:qsTr("Play"); compact:true; emphasized:true; enabled:false } TubeIconAction { glyph:"save"; showLabel:false; enabled:false } }
                    }
                }
                Repeater {
                    model:[{title:qsTr("Surface"),key:"ui_canvas",values:["ambience","editorial"],labels:[qsTr("Wallpaper"),qsTr("Plain")]},
                           {title:qsTr("Density"),key:"ui_density",values:["compact","balanced","comfortable"],labels:[qsTr("Compact"),qsTr("Balanced"),qsTr("Comfortable")]},
                           {title:qsTr("Text size"),key:"ui_text",values:["small","medium","large"],labels:[qsTr("Small"),qsTr("Medium"),qsTr("Large")]},
                           {title:qsTr("Icon style"),key:"ui_icon_style",values:["sailfish","original"],labels:[qsTr("Sailfish"),qsTr("TubeFish original")]},
                           {title:qsTr("Icon size"),key:"ui_icons",values:["small","medium","large"],labels:[qsTr("Small"),qsTr("Medium"),qsTr("Large")]}]
                    Column {
                        id:choice; x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall
                        property var option:modelData
                        property string selected:({ui_canvas:app.backend.uiCanvas,ui_density:app.backend.uiDensity,ui_text:app.backend.uiText,ui_icons:app.backend.uiIcons,ui_icon_style:app.backend.uiIconStyle})[option.key]
                        Label { text:choice.option.title; font.pixelSize:Theme.fontSizeSmall * app.textScale; font.weight:Font.Medium; color:app.textInk }
                        Row {
                            width:parent.width; spacing:Theme.paddingSmall
                            Repeater {
                                model:choice.option.values
                                TubeButton {
                                    width:(parent.width-(choice.option.values.length-1)*parent.spacing)/choice.option.values.length
                                    text:choice.option.labels[index]; compact:true; wrapText:true; emphasized:choice.selected===modelData
                                    enabled:app.backend.settingsLoaded && !app.backend.interfaceSaving
                                    onClicked:app.backend.interfacePreference(choice.option.key,modelData)
                                }
                            }
                        }
                    }
                }
            }
            Column {
                width:parent.width; spacing:Theme.paddingMedium; visible:page.section==="links"
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"link"; title:qsTr("Supported links"); subtitle:"youtube.com · youtu.be · PeerTube · Vimeo · Dailymotion"; enabled:false }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("System dispatch and Android forwarding depend on Sailfish. Copy a link to open it directly."); wrapMode:Text.Wrap; color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeSmall * app.textScale }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"links"; title:qsTr("Open copied link"); onClicked:app.openCopiedLink() }
                SectionHeader { text:qsTr("Native browser routing") }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; wrapMode:Text.Wrap; color:app.textInk; font.pixelSize:Theme.fontSizeSmall*app.textScale; text:qsTr("This optional chooser changes native HTTP and HTTPS defaults. Supported media links ask to open in TubeFish; other links continue to Jolla Browser. Both existing defaults must be Jolla Browser.") }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"copy"; title:qsTr("Copy setup command"); subtitle:qsTr("Run as the normal phone user."); onClicked:{Clipboard.text="python3 /usr/share/harbour-tubefish/tools/android-links.py enable";app.showToast(qsTr("Run the copied command in Terminal"))} }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"copy"; title:qsTr("Copy restore command"); subtitle:qsTr("Restore the previous browser defaults."); onClicked:{Clipboard.text="python3 /usr/share/harbour-tubefish/tools/android-links.py disable";app.showToast(qsTr("Restore command copied"))} }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; wrapMode:Text.Wrap; color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale; text:qsTr("Android AppSupport can call Jolla Browser directly, bypassing this chooser. Changing native defaults does not enable Android link prompts on that route. Links kept inside an Android browser are also outside this chooser.") }
            }
            Column {
                width:parent.width; spacing:Theme.paddingSmall; visible:page.section==="web"
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Sign-in browser"); font.weight:Font.DemiBold; color:app.textInk }
                TubeToggle { text:qsTr("Block third-party cookies"); description:qsTr("Keep first-party sign-in cookies."); checked:app.backend.webBlockThirdParty;  enabled:!app.backend.interfaceSaving; onClicked:app.backend.interfacePreference("web_block_third_party",!checked) }
                TubeToggle { text:qsTr("Tracking protection"); description:qsTr("Use Gecko's tracking protection lists."); checked:app.backend.webTrackingProtection;  enabled:!app.backend.interfaceSaving; onClicked:app.backend.interfacePreference("web_tracking_protection",!checked) }
                TubeToggle { text:qsTr("Do Not Track"); checked:app.backend.webDoNotTrack;  enabled:!app.backend.interfaceSaving; onClicked:app.backend.interfacePreference("web_do_not_track",!checked) }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Applies to the next sign-in. If login fails, check cookie compatibility."); wrapMode:Text.Wrap; color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall * app.textScale }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Native playback"); font.weight:Font.DemiBold; color:app.textInk }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"account"; title:qsTr("Account use"); subtitle:qsTr("Account-free by default"); onClicked:pageStack.push(Qt.resolvedUrl("TubeAccountsPage.qml")) }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"sponsorblock"; title:qsTr("SponsorBlock"); subtitle:app.backend.sponsorBlock ? qsTr("On") : qsTr("Off"); onClicked:pageStack.push(Qt.resolvedUrl("SponsorBlockPage.qml")) }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("No general native ad blocker. SponsorBlock skips marked segments."); wrapMode:Text.Wrap; color:app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall * app.textScale }
            }
            Column {
                width:parent.width; spacing:Theme.paddingMedium; visible:page.section==="about"
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:"TubeFish 0.5.7"; font.pixelSize:Theme.fontSizeLarge * app.textScale }
                TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"settings"; title:qsTr("Playback tools"); subtitle:"yt-dlp · ffmpeg"; onClicked:pageStack.push(Qt.resolvedUrl("ProvidersPage.qml")) }
                Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; text:qsTr("Native video client derived from FinTube. GPLv3."); wrapMode:Text.Wrap; color:Theme.secondaryColor; font.pixelSize:Theme.fontSizeSmall * app.textScale }
            }

        }
    }

    // Folder picker for the download location. TubeFish runs inside Sailjail, so the picker may only browse and
    // write anywhere in the home tree; Python validates the pick is writable before saving.
    Component {
        id: folderPickerPage
        FolderPickerPage {
            onSelectedPathChanged: {
                app.backend.setDownloadDir(selectedPath, function(r) {
                    page.dlError = (r && r.ok === false) ? (r.error || qsTr("Couldn't use that folder.")) : ""
                })
            }
        }
    }
}
