#ifndef TUBEFISH_YOUTUBEWEBLOGIN_H
#define TUBEFISH_YOUTUBEWEBLOGIN_H

#include <QObject>
#include <QProcess>
#include <QTemporaryDir>
#include <QTimer>
#include <QUrl>
#include <memory>

// The browser runs in a child of the existing Sailjail process, never via an
// external browser or invoker. Only a fresh RAM-backed profile is handed over.
class YoutubeWebLogin : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(bool browserOpen READ browserOpen NOTIFY busyChanged)
public:
    explicit YoutubeWebLogin(QObject *parent = nullptr);
    ~YoutubeWebLogin() override;
    bool busy() const { return bool(m_profile); }
    bool browserOpen() const { return m_process.state() != QProcess::NotRunning; }
    Q_INVOKABLE void start(bool blockThirdParty, bool trackingProtection, bool doNotTrack);
    Q_INVOKABLE void cancel();
    Q_INVOKABLE void releaseProfile();
    static int runHelper(int argc, char **argv);
signals:
    void busyChanged();
    void profileReady(QString profilePath);
    void failed(QString message);
private:
    QProcess m_process;
    QTimer m_deadline;
    std::unique_ptr<QTemporaryDir> m_profile;
    bool m_cancelled = false;
    bool m_timedOut = false;
    void finish(int code, QProcess::ExitStatus status);
};

class YoutubeLoginWindow : public QObject
{
    Q_OBJECT
public:
    explicit YoutubeLoginWindow(const QString &profile, QObject *parent = nullptr)
        : QObject(parent), m_profile(profile) {}
    Q_INVOKABLE QString trustedHost(const QUrl &url) const;
    Q_INVOKABLE bool canConnect(const QUrl &url) const;
    Q_INVOKABLE QString blockedPageMessage(const QUrl &url) const;
    Q_INVOKABLE void accept(const QUrl &url);
    Q_INVOKABLE void cancel();
signals:
    void closing();
private:
    QString m_profile;
    bool m_closing = false;
};
#endif
