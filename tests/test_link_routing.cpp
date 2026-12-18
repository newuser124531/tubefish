#include "linkrouting.h"
#include "youtubeloginpolicy.h"
#include <QCoreApplication>
#include <cstdio>

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    int checks = 0;
    const QStringList supported = QStringList() << "https://youtu.be/abcdefghijk"
         << "https://www.youtube.com/watch?v=abcdefghijk&t=30"
         << "https://M.YOUTUBE.COM/shorts/abcdefghijk"
         << "https://vimeo.com/123" << "https://archive.org/details/film"
         << "https://www.dailymotion.com/video/x123";
    for (const QString &text : supported) {
        const QUrl url = TubeLinkRouting::webUrl(text);
        if (!url.isValid() || !TubeLinkRouting::mediaHost(url)) return 1;
        ++checks;
    }
    const QStringList other = QStringList() << "https://example.org/page?x=1&y=two"
         << "https://youtube.com.example.org/video" << "https://notyoutube.com/watch"
         << "https://accounts.google.com/login";
    for (const QString &text : other) {
        const QUrl url = TubeLinkRouting::webUrl(text);
        if (!url.isValid() || TubeLinkRouting::mediaHost(url)) return 2;
        ++checks;
    }
    const QStringList invalid = QStringList() << "javascript:alert(1)" << "file:///etc/passwd"
         << "https://user:password@youtube.com/watch" << "https://"
         << "https://youtu.be/video\n--argument" << QString(4097, 'a');
    for (const QString &text : invalid) {
        if (TubeLinkRouting::webUrl(text).isValid()) return 3;
        ++checks;
    }
    const QStringList handoff = QStringList()
        << "https://accounts.youtube.com/accounts/SetSID"
        << "https://gds.google.com/gds/welcome"
        << "https://myaccount.google.com/interstitials/agegraceperiod"
        << "https://www.google.com/accounts/SetSID"
        << "https://google.com/settings/interstitials/twosvupgrade"
        << "https://accounts.google.com/v3/signin/identifier";
    for (const QString &text : handoff) {
        const QUrl url(text);
        if (TubeYouTubeLogin::trustedHost(url) != url.host() || TubeYouTubeLogin::canConnect(url)) return 4;
        ++checks;
    }
    const QStringList blocked = QStringList()
        << "https://gds.google.com.example.org/gds/welcome"
        << "http://gds.google.com/gds/welcome"
        << "https://sites.google.com/view/example"
        << "https://myaccount.google.com.example.org/interstitials/agegraceperiod"
        << "http://myaccount.google.com/interstitials/agegraceperiod"
        << "https://myaccount.google.com:444/"
        << "https://user@myaccount.google.com/"
        << "https://www.google.com/search"
        << "https://www.google.com/accounts-help"
        << "https://www.google.com/accounts/../search"
        << "https://www.google.com/accounts%2Fsearch"
        << "https://accounts.google.com/o/oauth2/v2/auth";
    for (const QString &text : blocked) {
        const QUrl url(text);
        if (!TubeYouTubeLogin::trustedHost(url).isEmpty() || TubeYouTubeLogin::canConnect(url)) return 5;
        ++checks;
    }
    if (!TubeYouTubeLogin::canConnect(QUrl("https://www.youtube.com/"))) return 6;
    ++checks;
    const QUrl blockedWithParameters("https://user:password@example.org/private?sid=secret#fragment");
    if (TubeYouTubeLogin::diagnosticDestination(blockedWithParameters) != QStringLiteral("https://example.org")
            || TubeYouTubeLogin::diagnosticDestination(QUrl("intent:private")) != QStringLiteral("intent:"))
        return 7;
    checks += 2;
    std::printf("%d native URL routing checks passed\n", checks);
    return 0;
}
