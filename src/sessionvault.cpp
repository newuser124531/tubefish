#include "sessionvault.h"
#include <Secrets/secret.h>
#include <Secrets/storesecretrequest.h>
#include <Secrets/storedsecretrequest.h>
#include <Secrets/deletesecretrequest.h>
#include <Secrets/result.h>

using namespace Sailfish::Secrets;

static Secret::Identifier sessionIdentifier(bool legacy = false)
{
    // Standalone secret in the default storage plugin; its payload is separately
    // encrypted by the default encryption plugin and protected by the device lock.
    return Secret::Identifier(QStringLiteral("org.tubefish.TubeFish.youtube-session.v1"),
                              QString(), legacy ? SecretManager::DefaultEncryptedStoragePluginName : SecretManager::DefaultStoragePluginName);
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
            emit completed(QStringLiteral("restoreQuietly"), false, QString());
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
        QString data;
        if (ok && restoring) {
            const auto bytes = static_cast<StoredSecretRequest *>(request)->secret().data();
            if (!bytes.isEmpty() && bytes.size() <= 1024 * 1024) data = QString::fromUtf8(bytes);
            else { ok = false; error = -2; }
        }
        m_request = nullptr;
        m_operation.clear();
        request->deleteLater();
        // Only fall back if the preferred store explicitly says no secret exists.
        // Never fall back from a locked/failed primary store to stale credentials.
        if (restoring && !ok && absent && !m_legacy) {
            readSecret(operation == QStringLiteral("restore"), true);
            return;
        }
        if (operation == QStringLiteral("forget")) {
            if (!m_legacy) {
                m_primaryDeleteOk = ok || absent;
                m_primaryDeleteError = m_primaryDeleteOk ? 0 : error;
                deleteSecret(true);
                return;
            }
            // Verify both locations; do not clear the restore-block flag on partial deletion.
            ok = m_primaryDeleteOk && (ok || absent);
            if (!m_primaryDeleteOk) error = m_primaryDeleteError;
        }
        setLastError(ok ? 0 : error);
        emit busyChanged();
        // Never log payloads or raw service errors.
        emit completed(operation, ok, data);
    });
    request->startRequest();
}

void SessionVault::store(const QString &session)
{
    if (busy()) return;
    const QByteArray data = session.toUtf8();
    if (data.isEmpty() || data.size() > 1024 * 1024) {
        setLastError(-2);
        emit completed(QStringLiteral("store"), false, QString());
        return;
    }
    m_legacy = false;
    setLastError(0);
    Secret secret(sessionIdentifier());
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
    track(request, QStringLiteral("store"));
}

void SessionVault::restore()
{
    restoreWithInteraction(true);
}

void SessionVault::restoreQuietly()
{
    restoreWithInteraction(false);
}

void SessionVault::restoreWithInteraction(bool interactive)
{
    if (busy()) return;
    setLastError(0);
    readSecret(interactive, false);
}

void SessionVault::readSecret(bool interactive, bool legacy)
{
    m_legacy = legacy;
    auto *request = new StoredSecretRequest(this);
    request->setManager(&m_manager);
    request->setIdentifier(sessionIdentifier(legacy));
    request->setUserInteractionMode(interactive ? SecretManager::SystemInteraction : SecretManager::PreventInteraction);
    track(request, interactive ? QStringLiteral("restore") : QStringLiteral("restoreQuietly"));
}

void SessionVault::forget()
{
    if (busy()) return;
    setLastError(0);
    deleteSecret(false);
}

void SessionVault::deleteSecret(bool legacy)
{
    m_legacy = legacy;
    auto *request = new DeleteSecretRequest(this);
    request->setManager(&m_manager);
    request->setIdentifier(sessionIdentifier(legacy));
    request->setUserInteractionMode(SecretManager::SystemInteraction);
    track(request, QStringLiteral("forget"));
}
