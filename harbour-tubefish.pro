# Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: harbour-fintube.pro.
# TubeFish application, native platform integrations and installed runtime assets.

TARGET = harbour-tubefish

CONFIG += sailfishapp sailfishapp_i18n link_pkgconfig
# Hardware-decode path (droideglsink -> EGLImage -> GL_TEXTURE_EXTERNAL_OES): egl for the
# EGLImage/display calls, nemo-gstreamer-interfaces for nemo_gst_egl_image_memory_create_image.
# QT += opengl pulls in both the legacy QGLShaderProgram the renderer uses and the GLESv2
# link (Qt is built against GLES2 here), matching MicroTube's known-good setup. All only
# exercised at runtime when YOUFISH_HWDEC=1.
# network: QNetworkDiskCache backs the QML image loader's on-disk thumbnail cache (main.cpp).
QT += opengl network dbus
PKGCONFIG += sailfishsecrets sailfishwebengine qt5embedwidget
INCLUDEPATH += /usr/include/Sailfish
PKGCONFIG += gstreamer-1.0 gstreamer-app-1.0 gstreamer-video-1.0 \
             egl nemo-gstreamer-interfaces-1.0

# Explicit platform libraries preserve Sailfish launcher and booster linkage.
LIBS += -lsailfishapp -lmdeclarativecache5
QMAKE_LFLAGS += -pie -rdynamic

# Keep qmake's compile intermediates out of the source root: all .o / moc_* / qrc_* land under
# .build/ instead of scattering across the project dir. The final binary + Makefile still sit at
# the root, where %qmake5_install expects them, so packaging is unaffected.
OBJECTS_DIR = .build/obj
MOC_DIR     = .build/moc
RCC_DIR     = .build/rcc

SOURCES += src/youtubeweblogin.cpp \
           src/linkrouter.cpp \
           src/sessionvault.cpp \
           src/harbour-tubefish.cpp \
           src/videoplayer.cpp \
           src/hwvideosink.cpp

HEADERS += src/urlinbox.h \
           src/linkrouter.h \
           src/linkrouting.h \
           src/youtubeweblogin.h \
           src/youtubeloginpolicy.h \
           src/sessionvault.h \
           src/videoplayer.h \
           src/hwvideosink.h

DISTFILES += \
    qml/harbour-tubefish.qml \
    qml/StartupError.qml \
    qml/auth/YouTubeLogin.qml \
    qml/Backend.qml \
    qml/logic.js \
    qml/IconDefinitions.js \
    qml/PlaybackPresentation.qml \
    qml/MprisControls.qml \
    qml/pages/HomePage.qml \
    qml/pages/TubeNavigation.qml \
    qml/pages/TubeHeader.qml \
    qml/pages/TubeFeedHeading.qml \
    qml/pages/TubePage.qml \
    qml/pages/TubeArtwork.qml \
    qml/pages/TubeCollectionCard.qml \
    qml/pages/TubeEmptyState.qml \
    qml/pages/TubeTabs.qml \
    qml/pages/TubePlaylistActionsSheet.qml \
    qml/pages/TubeToggle.qml \
    qml/pages/TubeSheet.qml \
    qml/pages/TubeFilterSheet.qml \
    qml/pages/TubeSearchFilterSheet.qml \
    qml/pages/TubeQuickActions.qml \
    qml/pages/TubeSelectionMark.qml \
    qml/pages/TubeSettingsDetailPage.qml \
    qml/pages/TubePlaylistPickerSheet.qml \
    qml/pages/TubeIconAction.qml \
    qml/pages/TubeSelection.qml \
    qml/pages/TubeSelectionBar.qml \
    qml/pages/TubeBulkActionsPage.qml \
    qml/pages/TubeVideoMetadata.qml \
    qml/pages/TubeVideoActionsPage.qml \
    qml/pages/TubePeerLoginPage.qml \
    qml/pages/TubeButton.qml \
    qml/pages/TubeButtonGroup.qml \
    qml/pages/TubeDescription.qml \
    qml/pages/TubeCreatorHeading.qml \
    qml/pages/TubeVideoHeading.qml \
    qml/pages/TubeSectionToggle.qml \
    qml/pages/TubeRelatedRow.qml \
    qml/pages/TubeNavIcon.qml \
    qml/pages/TubeActionRow.qml \
    qml/pages/TubeLibraryPage.qml \
    qml/pages/TubeSourcesPage.qml \
    qml/pages/TubeCreatorPage.qml \
    qml/pages/TubeFollowsPage.qml \
    qml/pages/TubeAccountsPage.qml \
    qml/pages/TubeDownloadQueuePage.qml \
    qml/pages/TubePlayQueuePage.qml \
    qml/pages/TubeQueueDrag.qml \
    qml/pages/SearchPage.qml \
    qml/pages/VideoPage.qml \
    qml/pages/TransportControls.qml \
    qml/pages/TubePlaybackBack.qml \
    qml/pages/SubscriptionsPage.qml \
    qml/pages/ChannelPage.qml \
    qml/pages/SettingsPage.qml \
    qml/pages/SponsorBlockPage.qml \
    qml/pages/DownloadsPage.qml \
    qml/pages/MorePage.qml \
    qml/pages/ProvidersPage.qml \
    qml/pages/YtAccountsPage.qml \
    qml/pages/LocalPlayerPage.qml \
    qml/pages/PlaylistsPage.qml \
    qml/pages/PlaylistPage.qml \
    qml/pages/AddToPlaylistPage.qml \
    qml/pages/ChannelPlaylistsPage.qml \
    qml/pages/WatchOverlay.qml \
    qml/pages/EqualizerPage.qml \
    qml/pages/HistoryPage.qml \
    qml/pages/KeepDisplayOn.qml \
    qml/pages/KeepAwake.qml \
    qml/cover/CoverPage.qml \
    python/youfish.py \
    python/innertube.py \
    harbour-tubefish.desktop \
    rpm/harbour-tubefish.spec \
    translations/*.ts

DISTFILES += $$files(qml/pages/tube-icons/*.png)

# Translations. sailfishapp_i18n runs lupdate over qml/ and src/ at build time, which refreshes
# the template translations/harbour-tubefish.ts (what translators copy) and every file listed
# below, then lrelease turns each listed file into a .qm under /usr/share/harbour-tubefish/
# translations. Unfinished strings are left out, so they fall back to English.
# The -en file is not a translation: it only holds English plural forms (see main()).
# To add a language: copy the template to translations/harbour-tubefish-<lang>.ts, add it here.
TRANSLATIONS += translations/harbour-tubefish-en.ts

# Ship the Python backend alongside the QML. sailfishapp.prf already installs the
# qml/ tree and the .desktop file; this adds our python/ modules. Listed one by one so the
# test suite and any local __pycache__ stay out of the package (the RPM's own byte-compile
# step adds bytecode for the device's Python).
python.files = python/youfish.py python/innertube.py python/ytm.py python/tubefish_sources.py python/tubefish_downloads.py python/tubefish_accounts.py python/youtube_web_login.py
python.path = /usr/share/$${TARGET}/python
INSTALLS += python

# Launcher icon (rasterised from icons/tubefish.svg) at the four Sailfish densities.
icon86.files  = icons/86x86/$${TARGET}.png
icon86.path   = /usr/share/icons/hicolor/86x86/apps
icon108.files = icons/108x108/$${TARGET}.png
icon108.path  = /usr/share/icons/hicolor/108x108/apps
icon128.files = icons/128x128/$${TARGET}.png
icon128.path  = /usr/share/icons/hicolor/128x128/apps
icon172.files = icons/172x172/$${TARGET}.png
icon172.path  = /usr/share/icons/hicolor/172x172/apps
INSTALLS += icon86 icon108 icon128 icon172

linkdesktop.files = harbour-tubefish-links.desktop
linkdesktop.path = /usr/share/applications
linkprofiles.files = packaging/harbour-tubefish.profile packaging/harbour-tubefish-links.profile
linkprofiles.path = /etc/sailjail/permissions
linktools.files = tools/android-links.py
linktools.path = /usr/share/$${TARGET}/tools
INSTALLS += linkdesktop linkprofiles linktools

# D-Bus auto-activation service: lets the URL dispatcher cold-start a single TubeFish instance
# and deliver openUrl. Without it, cold-launch activation fails and races the Exec fallback,
# which crashes the app a couple seconds in. Mirrors MicroTube's setup.
