// Exercise the real SDK's Qt 5.6 and Silica text layout without a GPU or display.
#include <QGuiApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickRenderControl>
#include <QQuickWindow>
#include <QDebug>
#include <QVariant>
#include <QJSValue>
#include <QEventLoop>
#include <QTimer>
#include <memory>
#include <cstdio>
#include <unistd.h>

int main(int argc, char **argv)
{
    alarm(90);
    qInstallMessageHandler([](QtMsgType, const QMessageLogContext &, const QString &message) {
        std::fprintf(stderr, "%s\n", message.toLocal8Bit().constData());
    });
    std::fprintf(stderr, "Starting native Silica layout checks\n");
    QGuiApplication app(argc, argv);
    std::fprintf(stderr, "Native GUI platform initialized\n");
    QQmlEngine engine;
    QQuickRenderControl control;
    QQuickWindow window(&control);
    QQmlComponent component(&engine, QUrl::fromLocalFile(QStringLiteral("/source/tests/layout/LayoutFixture.qml")));
    std::unique_ptr<QObject> object(component.create());
    if (!object) { qCritical() << component.errors(); return 1; }
    auto *root = qobject_cast<QQuickItem *>(object.get());
    std::fprintf(stderr, "Theme: %s\n",root->property("themeMetrics").toString().toLocal8Bit().constData());
    root->setParentItem(window.contentItem());
    int configurations = 0;
    const QStringList scales = {QStringLiteral("small"), QStringLiteral("medium"), QStringLiteral("large")};
    for (const QString &style : {QStringLiteral("sailfish"), QStringLiteral("original")})
    for (const QString &text : scales)
    for (const QString &icons : scales)
    for (const QString &density : {QStringLiteral("compact"), QStringLiteral("balanced"), QStringLiteral("comfortable")})
    for (int width : {540, 720, 1080}) {
        root->setProperty("iconStyle", style);
        root->setProperty("textSetting", text);
        root->setProperty("iconSetting", icons);
        root->setProperty("densitySetting", density);
        root->setWidth(width);
        QCoreApplication::processEvents();
        control.polishItems();
        QCoreApplication::processEvents();
        control.polishItems();
        QVariant result;
        if (!QMetaObject::invokeMethod(root, "checkLayout", Q_RETURN_ARG(QVariant, result))) return 2;
        if (result.userType() == qMetaTypeId<QJSValue>()) result = result.value<QJSValue>().toVariant();
        if (result.type() != QVariant::List) { qCritical() << "Invalid check result" << result; return 4; }
        const QVariantList failures = result.toList();
        if (!failures.isEmpty()) {
            qCritical() << "Layout failed" << style << text << icons << density << width << failures;
            return 3;
        }
        ++configurations;
    }
    for (const QString &page : {QStringLiteral("TubeBulkActionsPage"), QStringLiteral("ChannelPage"),
            QStringLiteral("SubscriptionsPage"), QStringLiteral("TubeLibraryPage"), QStringLiteral("SettingsPage"),
            QStringLiteral("PlaylistsPage"), QStringLiteral("PlaylistPage"), QStringLiteral("HistoryPage"),
            QStringLiteral("SearchPage"), QStringLiteral("TubeVideoActionsPage"), QStringLiteral("TubeDescription"), QStringLiteral("RelatedPage"), QStringLiteral("TubeRelatedRow"),
            QStringLiteral("TubeVideoHeading"), QStringLiteral("TubeSectionToggle")}) {
        QQmlComponent check(&engine, QUrl::fromLocalFile(QStringLiteral("/source/qml/pages/")+page+QStringLiteral(".qml")));
        if (check.isError()) { qCritical() << page << check.errors(); return 5; }
        if (!check.isReady()) { qCritical() << "Page did not compile" << page; return 6; }
    }
    for (const QString &path : {QStringLiteral("/source/qml/PlaybackPresentation.qml"), QStringLiteral("/source/qml/cover/CoverPage.qml")}) {
        QQmlComponent check(&engine,QUrl::fromLocalFile(path));
        if (!check.isReady()) { qCritical() << path << check.errors(); return 7; }
    }
    for (const QString &page : {QStringLiteral("TubeFilterSelector"), QStringLiteral("TubeSearchFilterSheet"), QStringLiteral("TubeFilterSheet")}) {
        QQmlComponent check(&engine,QUrl::fromLocalFile(QStringLiteral("/source/qml/pages/")+page+QStringLiteral(".qml")));
        if (!check.isReady()) { qCritical() << page << check.errors(); return 8; }
    }
    QQmlComponent filters(&engine,QUrl::fromLocalFile(QStringLiteral("/source/tests/layout/FiltersFixture.qml")));
    std::unique_ptr<QObject> filterObject(filters.create());
    auto *filterRoot = qobject_cast<QQuickItem *>(filterObject.get());
    if (!filterRoot) { qCritical() << filters.errors(); return 9; }
    filterRoot->setParentItem(window.contentItem());
    auto checkFilters = [&](const char *method) {
        QCoreApplication::processEvents(); control.polishItems();
        QVariant result;
        if (!QMetaObject::invokeMethod(filterRoot,method,Q_RETURN_ARG(QVariant,result))) return false;
        if (result.userType()==qMetaTypeId<QJSValue>()) result=result.value<QJSValue>().toVariant();
        if (result.type()!=QVariant::List || !result.toList().isEmpty()) { qCritical() << method << result; return false; }
        return true;
    };
    if (!checkFilters("checkState")) return 10;
    QMetaObject::invokeMethod(filterRoot,"openUploaded");
    QEventLoop animation;
    QTimer::singleShot(400,&animation,SLOT(quit()));
    animation.exec();
    if (!checkFilters("checkExpanded")) return 11;
    filterRoot->setParentItem(nullptr);
    qInfo() << "Native filter selection, Reset, Apply, cancellation, Shorts visibility and inline expansion checks passed";
    qInfo() << "20 native page/component compilation checks passed";
    root->setParentItem(nullptr);
    qInfo() << configurations << "native Qt/Silica layout configurations passed";
    return 0;
}
