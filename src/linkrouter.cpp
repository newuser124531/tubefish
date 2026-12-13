#include "linkrouter.h"
#include "linkrouting.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDebug>

static QDBusMessage openMessage(const QUrl &url, bool media)
{
    const QString service = media ? QStringLiteral("org.tubefish.TubeFish")
                                  : QStringLiteral("org.sailfishos.browser.ui");
    QDBusMessage message = QDBusMessage::createMethodCall(service,
        media ? QStringLiteral("/") : QStringLiteral("/ui"), service, QStringLiteral("openUrl"));
    message.setAutoStartService(true);
    message << (QStringList() << url.toString(QUrl::FullyEncoded));
    return message;
}

bool LinkRouter::openBrowser(const QString &text)
{
    const QUrl url = TubeLinkRouting::webUrl(text);
    if (m_busy || !url.isValid()) return false;
    m_busy = true;
    emit busyChanged();
    auto *watcher = new QDBusPendingCallWatcher(
        QDBusConnection::sessionBus().asyncCall(openMessage(url, false), 10000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher]() {
        QDBusPendingReply<> reply = *watcher;
        m_busy = false;
        emit busyChanged();
        emit browserOpened(!reply.isError());
        watcher->deleteLater();
    });
    return true;
}

int LinkRouter::run(int argc, char **argv)
{
    // This route never constructs a GUI, initializes a decoder or clears media buffers.
    QCoreApplication app(argc, argv);
    bool delivered = false;
    for (const QString &arg : app.arguments().mid(2)) {
        const QUrl url = TubeLinkRouting::webUrl(arg);
        if (!url.isValid()) continue;
        const QDBusMessage reply = QDBusConnection::sessionBus().call(
            openMessage(url, TubeLinkRouting::mediaHost(url)), QDBus::Block, 10000);
        if (reply.type() != QDBusMessage::ReplyMessage) {
            qWarning("TubeFish link routing failed; no URL was logged.");
            return 3;
        }
        delivered = true;
    }
    return delivered ? 0 : 2;
}
