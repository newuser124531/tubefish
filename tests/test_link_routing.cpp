#include "linkrouting.h"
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
    std::printf("%d native URL routing checks passed\n", checks);
    return 0;
}
