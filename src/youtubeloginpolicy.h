#ifndef TUBEFISH_YOUTUBELOGINPOLICY_H
#define TUBEFISH_YOUTUBELOGINPOLICY_H

#include <QByteArray>
#include <QStringList>
#include <QUrl>

namespace TubeYouTubeLogin {
inline bool isGoogleOAuth(const QUrl &url)
{
    return url.host().compare(QStringLiteral("accounts.google.com"), Qt::CaseInsensitive) == 0
        && url.path().startsWith(QStringLiteral("/o/oauth2"));
}

inline QString trustedHost(const QUrl &url)
{
    if (!url.isValid() || url.scheme() != QStringLiteral("https")
            || !url.userInfo().isEmpty() || (url.port() != -1 && url.port() != 443))
        return QString();

    const QString host = url.host().toLower();
    if (isGoogleOAuth(url)) return QString();

    static const QStringList hosts = QStringList() << QStringLiteral("www.youtube.com")
        << QStringLiteral("m.youtube.com") << QStringLiteral("youtube.com")
        << QStringLiteral("accounts.youtube.com") << QStringLiteral("accounts.google.com")
        << QStringLiteral("consent.google.com") << QStringLiteral("consent.youtube.com")
        << QStringLiteral("myaccount.google.com")
        << QStringLiteral("gds.google.com");
    if (hosts.contains(host)) return host;

    // Google also uses these first-party paths during account sign-in.
    const QString path = url.adjusted(QUrl::NormalizePathSegments).path(QUrl::FullyEncoded);
    if ((host == QStringLiteral("www.google.com") || host == QStringLiteral("google.com"))
            && (path == QStringLiteral("/accounts") || path.startsWith(QStringLiteral("/accounts/"))
                || path == QStringLiteral("/settings/interstitials/twosvupgrade")))
        return host;

    return QString();
}

inline bool canConnect(const QUrl &url)
{
    const QString host = trustedHost(url);
    return host == QStringLiteral("www.youtube.com") || host == QStringLiteral("m.youtube.com")
        || host == QStringLiteral("youtube.com");
}

inline QString diagnosticDestination(const QUrl &url)
{
    if (!url.isValid()) return QString();
    const QString scheme = url.scheme();
    if (scheme == QStringLiteral("https") || scheme == QStringLiteral("http")) {
        const QByteArray host = QUrl::toAce(url.host());
        if (!host.isEmpty()) return scheme + QStringLiteral("://") + QString::fromLatin1(host);
    }
    return scheme.isEmpty() ? QString() : scheme + QLatin1Char(':');
}
}

#endif
