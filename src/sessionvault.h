#ifndef TUBEFISH_SESSIONVAULT_H
#define TUBEFISH_SESSIONVAULT_H

#include <QObject>
#include <QString>
#include <QTimer>
#include <Secrets/secretmanager.h>
#include <Secrets/request.h>

// No requests are made until the user explicitly chooses an account action.
class SessionVault : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(int lastError READ lastError NOTIFY lastErrorChanged)
public:
    explicit SessionVault(QObject *parent = nullptr);
    bool busy() const { return m_request != nullptr; }
    int lastError() const { return m_lastError; }
    Q_INVOKABLE void store(const QString &session);
    Q_INVOKABLE void restore();
    Q_INVOKABLE void restoreQuietly();
    Q_INVOKABLE void forget();
signals:
    void busyChanged();
    void lastErrorChanged();
    void completed(QString operation, bool ok, QString session);
    void waiting();
private:
    Sailfish::Secrets::SecretManager m_manager;
    Sailfish::Secrets::Request *m_request = nullptr;
    QTimer m_wait;
    QString m_operation;
    int m_lastError = 0;
    bool m_legacy = false;
    bool m_primaryDeleteOk = true;
    int m_primaryDeleteError = 0;
    void setLastError(int code);
    void readSecret(bool interactive, bool legacy);
    void deleteSecret(bool legacy);
    void track(Sailfish::Secrets::Request *request, const QString &operation);
    void restoreWithInteraction(bool interactive);
};
#endif
