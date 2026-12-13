/* Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: src/harbour-fintube.cpp. */
// Sailfish launcher: boots qml/harbour-tubefish.qml and registers the C++ GStreamer VideoPlayer
// as a QML type. We use the manual view setup (instead of SailfishApp::main) so we can give QML's
// image loader a persistent on-disk cache for video/channel thumbnails.
#include <sailfishapp.h>
#include <QtQml>
#include <QGuiApplication>
#include <QQuickView>
#include <QQmlContext>
#include <QUrl>
#include <QQmlEngine>
#include <QQmlError>
#include <QDebug>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QQuickItem>
#include <QTimer>
#include "urlinbox.h"
#include <QQmlNetworkAccessManagerFactory>
#include <QNetworkAccessManager>
#include <QNetworkDiskCache>
#include <QStandardPaths>
#include <QDir>
#include <QFile>
#include <QLocale>
#include <QTranslator>
#include <gst/gst.h>
#include "videoplayer.h"
#include "sessionvault.h"
#include "youtubeweblogin.h"
#include "linkrouter.h"

// Redirect GStreamer's downloadbuffer (uridecodebin download=TRUE, used for seekable playback)
// off /tmp — which is tmpfs (RAM) on SailfishOS — onto persistent flash, so a long video's
// spooled buffer can't grow until it OOMs the phone. uridecodebin exposes no temp-location, so
// we steer it via TMPDIR (what downloadbuffer derives its temp path from). g_get_tmp_dir() caches
// on first use, so this must run before anything in the process reads it.
static void redirectMediaBufferToFlash(bool clearStale)
{
    const QString mediaBuf = QDir::homePath() + "/.cache/org.tubefish/TubeFish/mediabuf";
    QDir d(mediaBuf);
    d.mkpath(".");
    // Drop stale spill from a previous (possibly crashed) run so flash use stays bounded.
    if (clearStale) {
        const QStringList stale = d.entryList(QDir::Files | QDir::NoDotAndDotDot);
        for (const QString &f : stale)
            d.remove(f);
    }
    qputenv("TMPDIR", QFile::encodeName(mediaBuf));
}

// Persistent on-disk cache for QML network images, so video/channel thumbnails aren't
// re-downloaded every time a list scrolls back into view or the app restarts. 64 MB LRU keeps
// the small thumbs warm; the cache dir lives on flash under the standard CacheLocation.
class CachingNamFactory : public QQmlNetworkAccessManagerFactory
{
public:
    QNetworkAccessManager *create(QObject *parent) override
    {
        QNetworkAccessManager *nam = new QNetworkAccessManager(parent);
        QNetworkDiskCache *cache = new QNetworkDiskCache(nam);
        cache->setCacheDirectory(
            QStandardPaths::writableLocation(QStandardPaths::CacheLocation) + "/thumbs");
        cache->setMaximumCacheSize(64LL * 1024 * 1024);
        nam->setCache(cache);
        return nam;
    }
};

int main(int argc, char *argv[])
{
    if (argc > 1 && QByteArray(argv[1]) == "--route-web-link")
        return LinkRouter::run(argc, argv);
    if (argc > 1 && QByteArray(argv[1]) == "--tubefish-youtube-login")
        return YoutubeWebLogin::runHelper(argc, argv);
    // Use a timestamped diagnostic format only when explicitly requested.
    // The historical flag remains supported for existing troubleshooting setups.
    if (!qEnvironmentVariableIsEmpty("TUBEFISH_DEBUG") || !qEnvironmentVariableIsEmpty("YOUFISH_DEBUG"))
        qputenv("QT_MESSAGE_PATTERN", "[%{time hh:mm:ss.zzz}] [%{type}] %{message}");

    bool linkLaunch = false;
    for (int i = 1; i < argc; ++i) {
        const QUrl url(QString::fromLocal8Bit(argv[i]));
        if (url.scheme() == QStringLiteral("https") || url.scheme() == QStringLiteral("http")) {
            linkLaunch = true;
            break;
        }
    }
    redirectMediaBufferToFlash(!linkLaunch);
    qputenv("GST_REGISTRY", QFile::encodeName(QDir::homePath() + "/.cache/org.tubefish/TubeFish/gstreamer-registry.bin"));
    gst_init(&argc, &argv);

    // droidvdec (hardware H.264) can't load its codec libs on this hardware
    // (libandroidicu / apexcodecs) and stalls without ever producing a frame.
    // Demote it so auto-plugging falls back to software avdec_h264 everywhere.
    GstPluginFeature *droidvdec =
        gst_registry_lookup_feature(gst_registry_get(), "droidvdec");
    if (droidvdec) {
        gst_plugin_feature_set_rank(droidvdec, GST_RANK_NONE);
        gst_object_unref(droidvdec);
    }

    qmlRegisterType<VideoPlayer>("TubeFish", 1, 0, "VideoPlayer");
    qmlRegisterType<SessionVault>("TubeFish", 1, 0, "SessionVault");
    qmlRegisterType<YoutubeWebLogin>("TubeFish", 1, 0, "YoutubeWebLogin");

    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    app->setOrganizationName(QStringLiteral("org.tubefish"));
    app->setApplicationName(QStringLiteral("TubeFish"));
    // SailfishApp already loaded harbour-tubefish-<locale>.qm. Install two more translators on top,
    // in this order, so lookups go: the device language first, then English, then the source text.
    // The English file only fills in plurals ("%n video(s)" -> "1 video" / "5 videos"), so a phone
    // in a language nobody has translated yet still reads proper English instead of "video(s)".
    const QString i18nDir = SailfishApp::pathTo(QStringLiteral("translations")).toLocalFile();
    QTranslator *english = new QTranslator(app.data());
    if (english->load(QStringLiteral("harbour-tubefish-en"), i18nDir))
        app->installTranslator(english);
    QTranslator *native = new QTranslator(app.data());
    if (native->load(QLocale(), QStringLiteral("harbour-tubefish"), QStringLiteral("-"), i18nDir))
        app->installTranslator(native);
    QString launchUrl;
    for (const QString &arg : app->arguments().mid(1)) {
        const QUrl u(arg);
        if (u.isValid() && (u.scheme() == QStringLiteral("https") || u.scheme() == QStringLiteral("http")) && !u.host().isEmpty()) {
            launchUrl = arg;
            break;
        }
    }
    // Register the receiver before constructing QML. This avoids the race in
    // which activation waits for a QML adaptor and keeps the service identity
    // exactly aligned with the desktop file and Sailjail-generated service.
    UrlInbox inbox;
    QDBusConnection bus = QDBusConnection::sessionBus();
    const QString service = QStringLiteral("org.tubefish.TubeFish");
    const bool objectRegistered = bus.registerObject(QStringLiteral("/"), &inbox,
                                                     QDBusConnection::ExportScriptableSlots);
    const bool serviceRegistered = objectRegistered && bus.registerService(service);
    qInfo("TubeFish URL receiver: %s", serviceRegistered ? "registered" : "registration failed");
    if (!serviceRegistered && !launchUrl.isEmpty()) {
        // If the desktop Exec path was used while TubeFish is already running,
        // pass the requested link to that instance rather than create two players.
        QDBusMessage call = QDBusMessage::createMethodCall(service, QStringLiteral("/"),
                                                          service, QStringLiteral("openUrl"));
        call << (QStringList() << launchUrl);
        if (bus.call(call, QDBus::Block, 3000).type() == QDBusMessage::ReplyMessage)
            return 0;
    }
    QScopedPointer<QQuickView> view(SailfishApp::createView());
    LinkRouter linkRouter;
    view->rootContext()->setContextProperty(QStringLiteral("tubeLinkRouter"), &linkRouter);
    // Release the GL context + scene graph when the window is hidden (display blank) and rebuild
    // them fresh on show. On this libhybris/EGL stack the default (persistent) path can leave the
    // cached GL textures — the glyph atlas and the video frame — dangling after a display-off/on
    // cycle, surfacing as a black video and garbled, green-tinted text on resume. Rebuilding on
    // show avoids the stale-resource corruption (at the cost of a slightly heavier first frame).
    view->setPersistentOpenGLContext(false);
    view->setPersistentSceneGraph(false);
    view->engine()->setNetworkAccessManagerFactory(new CachingNamFactory);
    QObject::connect(&inbox, &UrlInbox::received, view.data(), [&](const QString &url) {
        if (!view->rootObject()) return;
        qInfo("TubeFish URL receiver: link received"); // never log the URL
        if (!QMetaObject::invokeMethod(view->rootObject(), "requestExternalUrl", Q_ARG(QVariant, QVariant(url))))
            qWarning("TubeFish URL receiver: UI handoff unavailable");
        view->showFullScreen();
        view->raise();
        view->requestActivate();
    });
    if (!launchUrl.isEmpty()) inbox.openUrl(launchUrl);

    // Never leave an empty fullscreen window when the root QML cannot be loaded.
    // Queue the handler so we do not re-enter QQuickView while it is loading.
    bool startupFallback = false;
    QObject::connect(view.data(), &QQuickView::statusChanged, view.data(),
                     [&](QQuickView::Status status) {
        if (status != QQuickView::Error)
            return;
        for (const QQmlError &error : view->errors())
            qWarning() << "TubeFish startup:" << error.url().fileName()
                       << error.line() << error.description();
        if (startupFallback) {
            app->exit(1);
            return;
        }
        startupFallback = true;
        view->setSource(SailfishApp::pathTo(QStringLiteral("qml/StartupError.qml")));
    }, Qt::QueuedConnection);
    view->setSource(SailfishApp::pathTo(QStringLiteral("qml/harbour-tubefish.qml")));
    view->showFullScreen();
    QTimer::singleShot(0, &inbox, [&inbox]() { inbox.setReady(); });
    return app->exec();
}
