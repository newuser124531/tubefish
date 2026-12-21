#include "sessionvault.h"
#include <Secrets/storesecretrequest.h>
#include <Secrets/storedsecretrequest.h>
#include <Secrets/deletesecretrequest.h>
#include <Secrets/result.h>

using namespace Sailfish::Secrets;

Secret::Identifier SessionVault::sessionIdentifier(Slot slot)
{
    QString name = QStringLiteral("org.tubefish.TubeFish.youtube-session.v1");
    if (slot == SlotA) name = QStringLiteral("org.tubefish.TubeFish.youtube-session.v2.a");
    if (slot == SlotB) name = QStringLiteral("org.tubefish.TubeFish.youtube-session.v2.b");
    return Secret::Identifier(name, QString(), slot == Legacy
                              ? SecretManager::DefaultEncryptedStoragePluginName
                              : SecretManager::DefaultStoragePluginName);
}

SessionVault::SessionVault(QObject *parent) : QObject(parent)
{
    m_wait.setSingleShot(true);
    m_wait.setInterval(20000);
    connect(&m_wait, &QTimer::timeout, this, [this]() {
        // A non-interactive startup read must not leave account controls blocked forever.
        // Abandon only this read, never a store or delete which may still commit.
        if (m_request && m_operation == QStringLiteral("restoreQuietly")) {
            Request *abandoned = m_request;
            m_request = nullptr;
            m_operation.clear();
            abandoned->deleteLater();
            setLastError(-1); // local timeout, no service result
            emit busyChanged();
            emit completed(QStringLiteral("restoreQuietly"), false, QString(), m_slot);
        } else {
            emit waiting();
        }
    });
}

void SessionVault::setLastError(int code)
{
    if (m_lastError != code) { m_lastError = code; emit lastErrorChanged(); }
}

void SessionVault::track(Request *request, const QString &operation)
{
    m_request = request;
    m_operation = operation;
    emit busyChanged();
    m_wait.start();
    connect(request, &Request::statusChanged, this, [this, request, operation]() {
        if (request != m_request || request->status() != Request::Finished)
            return;
        m_wait.stop();
        const Result result = request->result();
        bool ok = result.code() == Result::Succeeded;
        int error = ok ? 0 : static_cast<int>(result.errorCode());
        const bool restoring = operation == QStringLiteral("restore") || operation == QStringLiteral("restoreQuietly");
        const bool absent = result.errorCode() == Result::InvalidSecretError;
        const Slot slot = m_slot;
        QString data;
        if (ok && restoring) {
            const auto bytes = static_cast<StoredSecretRequest *>(request)->secret().data();
            if (!bytes.isEmpty() && bytes.size() <= 1024 * 1024) data = QString::fromUtf8(bytes);
            else { ok = false; error = -2; }
        }
        m_request = nullptr;
        m_operation.clear();
        request->deleteLater();

        // Standalone secrets cannot be overwritten. Only remove the inactive slot
        // after a duplicate result, then try the write once more.
        if (operation == QStringLiteral("store") && result.errorCode() == Result::SecretAlreadyExistsError) {
            m_replacement = static_cast<StoreSecretRequest *>(request)->secret().data();
            deleteSecret(QStringLiteral("clearInactive"), slot);
            return;
        }
        QString completedOperation = operation;
        if (operation == QStringLiteral("clearInactive")) {
            const QByteArray replacement = m_replacement;
            m_replacement.clear();
            if (ok || absent) {
                writeSecret(replacement, slot, QStringLiteral("retryStore"));
                return;
            }
            completedOperation = QStringLiteral("store");
        } else if (operation == QStringLiteral("retryStore")) {
            completedOperation = QStringLiteral("store");
        }
        // Only fall back if the preferred store explicitly says no secret exists.
        // This compatibility read applies only to sessions saved before v0.5.16.
        if (restoring && !ok && absent && slot == Original) {
            readSecret(operation == QStringLiteral("restore"), Legacy);
            return;
        }
        if (operation == QStringLiteral("forget")) {
            if (!ok && !absent && !m_deleteError)
                m_deleteError = error;
            if (slot != Legacy) {
                deleteSecret(operation, static_cast<Slot>(slot + 1));
                return;
            }
            ok = !m_deleteError;
            error = m_deleteError;
        }
        setLastError(ok ? 0 : error);
        emit busyChanged();
        // Never log payloads or raw service errors.
        emit completed(completedOperation, ok, data, slot);
    });
    request->startRequest();
}

void SessionVault::store(const QString &session, int activeSlot)
{
    if (busy()) return;
    const QByteArray data = session.toUtf8();
    if (data.isEmpty() || data.size() > 1024 * 1024) {
        setLastError(-2);
        emit completed(QStringLiteral("store"), false, QString(), activeSlot);
        return;
    }
    setLastError(0);
    // Keep the published slot readable until TubeFish commits the replacement in settings.
    writeSecret(data, activeSlot == SlotA ? SlotB : SlotA, QStringLiteral("store"));
}

void SessionVault::writeSecret(const QByteArray &data, Slot slot, const QString &operation)
{
    m_slot = slot;
    Secret secret(sessionIdentifier(slot));
    secret.setType(Secret::TypeBlob);
    secret.setData(data);
    auto *request = new StoreSecretRequest(this);
    request->setManager(&m_manager);
    request->setSecretStorageType(StoreSecretRequest::StandaloneDeviceLockSecret);
    request->setDeviceLockUnlockSemantic(SecretManager::DeviceLockVerifyLock);
    request->setAccessControlMode(SecretManager::OwnerOnlyMode);
    request->setEncryptionPluginName(SecretManager::DefaultEncryptionPluginName);
    request->setUserInteractionMode(SecretManager::SystemInteraction);
    request->setSecret(secret);
    track(request, operation);
}

void SessionVault::restore(int slot)
{
    restoreWithInteraction(true, slot);
}

void SessionVault::restoreQuietly(int slot)
{
    restoreWithInteraction(false, slot);
}

void SessionVault::restoreWithInteraction(bool interactive, int slot)
{
    if (busy()) return;
    setLastError(0);
    readSecret(interactive, slot == SlotA || slot == SlotB ? static_cast<Slot>(slot) : Original);
}

void SessionVault::readSecret(bool interactive, Slot slot)
{
    m_slot = slot;
    auto *request = new StoredSecretRequest(this);
    request->setManager(&m_manager);
    request->setIdentifier(sessionIdentifier(slot));
    request->setUserInteractionMode(interactive ? SecretManager::SystemInteraction : SecretManager::PreventInteraction);
    track(request, interactive ? QStringLiteral("restore") : QStringLiteral("restoreQuietly"));
}

void SessionVault::forget()
{
    if (busy()) return;
    setLastError(0);
    m_deleteError = 0;
    deleteSecret(QStringLiteral("forget"), Original);
}

void SessionVault::deleteSecret(const QString &operation, Slot slot)
{
    m_slot = slot;
    auto *request = new DeleteSecretRequest(this);
    request->setManager(&m_manager);
    request->setIdentifier(sessionIdentifier(slot));
    request->setUserInteractionMode(SecretManager::SystemInteraction);
    track(request, operation);
}
