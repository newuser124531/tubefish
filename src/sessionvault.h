#ifndef TUBEFISH_SESSIONVAULT_H
#define TUBEFISH_SESSIONVAULT_H

#include <QByteArray>
#include <QObject>
#include <QString>
#include <QTimer>
#include <Secrets/secret.h>
#include <Secrets/secretmanager.h>
#include <Secrets/request.h>

class SessionVault : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(int lastError READ lastError NOTIFY lastErrorChanged)
public:
    explicit SessionVault(QObject *parent = nullptr);
    bool busy() const { return m_request != nullptr; }
    int lastError() const { return m_lastError; }
    Q_INVOKABLE void store(const QString &session, int activeSlot);
    Q_INVOKABLE void restore(int slot);
    Q_INVOKABLE void restoreQuietly(int slot);
    Q_INVOKABLE void forget();
signals:
    void busyChanged();
    void lastErrorChanged();
    void completed(QString operation, bool ok, QString session, int slot);
    void waiting();
private:
    // The first three values are persisted in the account preferences.
    enum Slot { Original = 0, SlotA = 1, SlotB = 2, Legacy };

    Sailfish::Secrets::SecretManager m_manager;
    Sailfish::Secrets::Request *m_request = nullptr;
    QTimer m_wait;
    QString m_operation;
    int m_lastError = 0;
    Slot m_slot = Original;
    int m_deleteError = 0;
    QByteArray m_replacement;
    static Sailfish::Secrets::Secret::Identifier sessionIdentifier(Slot slot);
    void setLastError(int code);
    void writeSecret(const QByteArray &data, Slot slot, const QString &operation);
    void readSecret(bool interactive, Slot slot);
    void deleteSecret(const QString &operation, Slot slot);
    void track(Sailfish::Secrets::Request *request, const QString &operation);
    void restoreWithInteraction(bool interactive, int slot);
};
#endif
