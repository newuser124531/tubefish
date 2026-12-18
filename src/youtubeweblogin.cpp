#include "youtubeweblogin.h"
#include <QCoreApplication>
#include <sailfishapp.h>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QProcessEnvironment>
#include <QQmlContext>
#include <QQuickView>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStringList>
#include <QTimer>
#include <libsailfishwebengine/webengine.h>
#include <sys/stat.h>
#include <sys/statfs.h>
#include <sys/resource.h>
#include <sys/prctl.h>
#include <signal.h>
#include <unistd.h>

namespace {
const char *marker = "/.tubefish-connect";
const char *helperSwitch = "--tubefish-youtube-login";

bool ramProfileRoot()
{
    struct statfs fs;
    // Linux TMPFS_MAGIC. Do not silently leave a browser profile on flash.
    return ::statfs("/tmp", &fs) == 0 && static_cast<unsigned long>(fs.f_type) == 0x01021994UL;
}

bool validProfile(const QString &path)
{
    static const QRegularExpression expected(QStringLiteral("^/tmp/tubefish-youtube-[A-Za-z0-9]{6}$"));
    if (!expected.match(path).hasMatch() || !ramProfileRoot()) return false;
    struct stat st;
    const QByteArray bytes = QFile::encodeName(path);
    return ::lstat(bytes.constData(), &st) == 0 && S_ISDIR(st.st_mode)
        && st.st_uid == ::geteuid() && (st.st_mode & 0777) == 0700;
}

bool isGoogleOAuth(const QUrl &url)
{
    return url.host().compare(QStringLiteral("accounts.google.com"), Qt::CaseInsensitive) == 0
        && url.path().startsWith(QStringLiteral("/o/oauth2"));
}
}

YoutubeWebLogin::YoutubeWebLogin(QObject *parent) : QObject(parent)
{
    m_deadline.setSingleShot(true);
    m_deadline.setInterval(10 * 60 * 1000);
    connect(&m_deadline, &QTimer::timeout, this, [this]() {
        m_timedOut = true;
        if (browserOpen()) m_process.kill();
    });
    connect(&m_process, &QProcess::stateChanged, this, [this]() { emit busyChanged(); });
    connect(&m_process, static_cast<void (QProcess::*)(int, QProcess::ExitStatus)>(&QProcess::finished),
            this, &YoutubeWebLogin::finish);
    connect(&m_process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
        if (error != QProcess::FailedToStart) return;
        releaseProfile();
        emit failed(tr("Could not open the sign-in window."));
    });
}

YoutubeWebLogin::~YoutubeWebLogin()
{
    disconnect(&m_process, nullptr, this, nullptr);
    if (browserOpen()) {
        m_process.kill();
        m_process.waitForFinished(3000);
    }
    m_profile.reset();
}

void YoutubeWebLogin::start(bool blockThirdParty, bool trackingProtection, bool doNotTrack)
{
    if (busy()) return;
    if (!ramProfileRoot()) {
        emit failed(tr("Temporary private browser storage is unavailable."));
        return;
    }
    m_profile.reset(new QTemporaryDir(QStringLiteral("/tmp/tubefish-youtube-XXXXXX")));
    if (!m_profile->isValid() || !validProfile(m_profile->path())) {
        releaseProfile();
        emit failed(tr("Could not create a private browser profile."));
        return;
    }
    m_cancelled = false;
    m_timedOut = false;
    QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    // Never enable browser network/console debugging in an authentication window.
    env.remove(QStringLiteral("EMBED_CONSOLE"));
    env.remove(QStringLiteral("YOUFISH_DEBUG"));
    env.remove(QStringLiteral("QT_LOGGING_RULES"));
    env.remove(QStringLiteral("MOZ_LOG"));
    env.remove(QStringLiteral("MOZ_LOG_FILE"));
    env.remove(QStringLiteral("MOZILLA_PROFILE"));
    env.insert(QStringLiteral("TMPDIR"), m_profile->path());
    env.insert(QStringLiteral("TUBEFISH_WEB_COOKIES"), blockThirdParty ? QStringLiteral("1") : QStringLiteral("0"));
    env.insert(QStringLiteral("TUBEFISH_WEB_TRACKERS"), trackingProtection ? QStringLiteral("1") : QStringLiteral("0"));
    env.insert(QStringLiteral("TUBEFISH_WEB_DNT"), doNotTrack ? QStringLiteral("1") : QStringLiteral("0"));
    m_process.setProcessEnvironment(env);
    m_process.setStandardOutputFile(QProcess::nullDevice());
    m_process.setStandardErrorFile(QProcess::nullDevice());
    // Do not use applicationFilePath(): under the Sailfish booster it can refer
    // to the booster instead of this binary.
    m_process.start(QStringLiteral("/usr/bin/harbour-tubefish"),
                    QStringList() << QString::fromLatin1(helperSwitch) << m_profile->path());
    if (busy()) m_deadline.start();
    emit busyChanged();
}

void YoutubeWebLogin::cancel()
{
    if (!browserOpen()) return;
    m_cancelled = true;
    m_process.kill();
}

void YoutubeWebLogin::releaseProfile()
{
    if (browserOpen()) return;
    m_deadline.stop();
    m_profile.reset();
    emit busyChanged();
}

void YoutubeWebLogin::finish(int code, QProcess::ExitStatus status)
{
    m_deadline.stop();
    if (!m_profile) return;
    // The marker contains no credentials; only the explicit Connect action in
    // the local chrome writes it. A closed or crashed window is not consent.
    QFileInfo consent(m_profile->path() + QString::fromLatin1(marker));
    QFile receipt(consent.filePath());
    const bool confirmed = validProfile(m_profile->path()) && consent.isFile() && !consent.isSymLink() && consent.size() == 8
        && receipt.open(QIODevice::ReadOnly) && receipt.read(9) == QByteArray("connect\n");
    receipt.close();
    if (!m_cancelled && !m_timedOut && confirmed
            && (status == QProcess::CrashExit || (status == QProcess::NormalExit && code == 0))) {
        // A Gecko teardown failure after explicit Connect must not discard a
        // committed session. Python still verifies the marker, reads a consistent
        // SQLite snapshot and validates the account before activation.
        emit profileReady(m_profile->path());
        return;
    }
    releaseProfile();
    if (m_timedOut) emit failed(tr("Sign-in timed out."));
    else if (m_cancelled || (status == QProcess::NormalExit && code == 2)) emit failed(tr("Sign-in cancelled."));
    else if (status == QProcess::NormalExit && code == 3) emit failed(tr("Could not load the Sailfish sign-in browser."));
    else emit failed(tr("Sign-in interrupted. Try again."));
}

QString YoutubeLoginWindow::trustedHost(const QUrl &url) const
{
    if (!url.isValid() || url.scheme() != QStringLiteral("https")
            || !url.userInfo().isEmpty() || (url.port() != -1 && url.port() != 443)) return QString();
    const QString host = url.host().toLower();
    // YouTube can establish its first-party session on accounts.youtube.com
    // before returning to the site. Connect remains unavailable on that host.
    static const QStringList allowed = QStringList() << QStringLiteral("www.youtube.com")
        << QStringLiteral("m.youtube.com") << QStringLiteral("youtube.com")
        << QStringLiteral("accounts.youtube.com")
        << QStringLiteral("accounts.google.com") << QStringLiteral("consent.google.com")
        << QStringLiteral("consent.youtube.com");
    // This is ordinary first-party web sign-in, not an embedded OAuth client.
    if (isGoogleOAuth(url)) return QString();
    return allowed.contains(host) ? host : QString();
}

bool YoutubeLoginWindow::canConnect(const QUrl &url) const
{
    const QString host = trustedHost(url);
    return host == QStringLiteral("www.youtube.com") || host == QStringLiteral("m.youtube.com")
        || host == QStringLiteral("youtube.com");
}

QString YoutubeLoginWindow::blockedPageMessage(const QUrl &url) const
{
    if (isGoogleOAuth(url))
        return tr("This Google sign-in step requires a supported browser.");
    return tr("TubeFish stopped a redirect outside its YouTube sign-in pages.");
}

void YoutubeLoginWindow::accept(const QUrl &url)
{
    if (m_closing || !canConnect(url) || !validProfile(m_profile)) return;
    QSaveFile file(m_profile + QString::fromLatin1(marker));
    if (!file.open(QIODevice::WriteOnly) || file.write("connect\n") != 8 || !file.commit()) {
        cancel();
        return;
    }
    m_closing = true;
    emit closing();
}

void YoutubeLoginWindow::cancel()
{
    if (m_closing) return;
    m_closing = true;
    emit closing();
}

int YoutubeWebLogin::runHelper(int argc, char **argv)
{
    if (argc != 3 || !validProfile(QString::fromLocal8Bit(argv[2]))) return 3;
    const QString profile = QString::fromLocal8Bit(argv[2]);
    const pid_t parent = ::getppid();
    if (::prctl(PR_SET_PDEATHSIG, SIGTERM) != 0 || parent == 1 || ::getppid() != parent) return 3;
    // Do not generate a core dump containing browser/session memory.
    struct rlimit noCore = {0, 0};
    ::setrlimit(RLIMIT_CORE, &noCore);
    ::umask(0077);
    int guiArgc = 1;
    char *guiArgv[] = {argv[0], nullptr};
    std::unique_ptr<QGuiApplication> ownedApplication(SailfishApp::application(guiArgc, guiArgv));
    QGuiApplication &application = *ownedApplication;
    application.setOrganizationName(QStringLiteral("org.tubefish"));
    application.setApplicationName(QStringLiteral("TubeFish"));
    application.setQuitOnLastWindowClosed(false);
    YoutubeLoginWindow controller(profile);
    // Fresh, private RAM profile; apply policies before the first network load.
    QSaveFile prefs(profile + QStringLiteral("/user.js"));
    QByteArray config;
    config += QByteArray("user_pref(\"network.cookie.cookieBehavior\", ") + (qgetenv("TUBEFISH_WEB_COOKIES") != "0" ? "1" : "0") + ");\n";
    config += QByteArray("user_pref(\"privacy.trackingprotection.enabled\", ") + (qgetenv("TUBEFISH_WEB_TRACKERS") != "0" ? "true" : "false") + ");\n";
    config += QByteArray("user_pref(\"privacy.donottrackheader.enabled\", ") + (qgetenv("TUBEFISH_WEB_DNT") != "0" ? "true" : "false") + ");\n";
    if (!prefs.open(QIODevice::WriteOnly) || prefs.write(config) != config.size() || !prefs.commit()) return 3;
    // Only this process initializes Gecko. The media app's engine is untouched.
    SailfishOS::WebEngine::initialize(profile);
    std::unique_ptr<QQuickView> ownedView(SailfishApp::createView());
    QQuickView &view = *ownedView;
    view.rootContext()->setContextProperty(QStringLiteral("tubeLoginController"), &controller);
    view.rootContext()->setContextProperty(QStringLiteral("tubeBlockThirdParty"), qgetenv("TUBEFISH_WEB_COOKIES") != "0");
    view.rootContext()->setContextProperty(QStringLiteral("tubeTrackingProtection"), qgetenv("TUBEFISH_WEB_TRACKERS") != "0");
    view.rootContext()->setContextProperty(QStringLiteral("tubeDoNotTrack"), qgetenv("TUBEFISH_WEB_DNT") != "0");
    QObject::connect(&controller, &YoutubeLoginWindow::closing, &application, [&]() {
        // Do not destroy the QML button/window inside its own click callback.
        // Let the callback unwind before closing the view and stopping Gecko.
        QTimer::singleShot(0, &application, [&]() {
            view.hide();
            view.setSource(QUrl());
            QTimer::singleShot(0, &application, []() {
                SailfishOS::WebEngine::instance()->stopEmbedding();
            });
        });
    });
    QObject::connect(&application, &QGuiApplication::lastWindowClosed, &controller, &YoutubeLoginWindow::cancel);
    QObject::connect(SailfishOS::WebEngine::instance(), &SailfishOS::WebEngine::contextDestroyed,
                     &application, &QCoreApplication::quit);
    view.setSource(QUrl(QStringLiteral("file:///usr/share/harbour-tubefish/qml/auth/YouTubeLogin.qml")));
    if (view.status() == QQuickView::Error) return 3;
    view.showFullScreen();
    const int result = application.exec();
    return result == 0 && QFileInfo::exists(profile + QString::fromLatin1(marker)) ? 0 : 2;
}
