#ifndef TUBEFISH_URLINBOX_H
#define TUBEFISH_URLINBOX_H

#include <QObject>
#include <QStringList>
#include <QUrl>

// The platform dispatches URL lists. Some callers use a scalar instead.
// Export both signatures under the existing Sailjail-owned service name.
class UrlInbox : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.tubefish.TubeFish")
public:
    explicit UrlInbox(QObject *parent = nullptr) : QObject(parent) {}
    void setReady() {
        m_ready = true;
        if (!m_pending.isEmpty()) {
            const QString url = m_pending;
            m_pending.clear();
            emit received(url);
        }
    }
public slots:
    Q_SCRIPTABLE void openUrl(const QStringList &urls) {
        for (const QString &url : urls) {
            if (deliver(url)) break;
        }
    }
    Q_SCRIPTABLE void openUrl(const QString &url) { deliver(url); }
signals:
    void received(const QString &url);
private:
    bool deliver(const QString &text) {
        const QUrl url(text, QUrl::StrictMode);
        if (text.size() > 4096 || !url.isValid() || url.host().isEmpty()
                || !url.userInfo().isEmpty()
                || (url.scheme() != QStringLiteral("https") && url.scheme() != QStringLiteral("http")))
            return false;
        if (m_ready) emit received(text);
        else if (m_pending.isEmpty()) m_pending = text;
        return true;
    }
    QString m_pending;
    bool m_ready = false;
};
#endif
