#ifndef TUBEFISH_LINKROUTING_H
#define TUBEFISH_LINKROUTING_H

#include <QStringList>
#include <QUrl>

namespace TubeLinkRouting {
inline QUrl webUrl(const QString &text)
{
    if (text.isEmpty() || text.size() > 4096) return QUrl();
    for (const QChar c : text)
        if (c.unicode() < 0x20 || c.unicode() == 0x7f) return QUrl();
    const QUrl url(text, QUrl::StrictMode);
    if (!url.isValid() || url.host().isEmpty() || !url.userInfo().isEmpty()
            || (url.scheme() != QStringLiteral("http") && url.scheme() != QStringLiteral("https")))
        return QUrl();
    return url;
}

inline bool mediaHost(const QUrl &url)
{
    static const QStringList hosts = QStringList()
        << QStringLiteral("youtube.com") << QStringLiteral("www.youtube.com")
        << QStringLiteral("m.youtube.com") << QStringLiteral("music.youtube.com")
        << QStringLiteral("youtu.be") << QStringLiteral("youtube-nocookie.com")
        << QStringLiteral("www.youtube-nocookie.com") << QStringLiteral("dailymotion.com")
        << QStringLiteral("www.dailymotion.com") << QStringLiteral("dai.ly")
        << QStringLiteral("vimeo.com") << QStringLiteral("www.vimeo.com")
        << QStringLiteral("player.vimeo.com") << QStringLiteral("archive.org")
        << QStringLiteral("www.archive.org") << QStringLiteral("peertube.tv")
        << QStringLiteral("framatube.org") << QStringLiteral("tilvids.com");
    return url.isValid() && hosts.contains(url.host().toLower());
}
}
#endif
