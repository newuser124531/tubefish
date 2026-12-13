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
#include <memory>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QQmlEngine engine;
    QQuickRenderControl control;
    QQuickWindow window(&control);
    QQmlComponent component(&engine, QUrl::fromLocalFile(QStringLiteral("/source/tests/layout/LayoutFixture.qml")));
    std::unique_ptr<QObject> object(component.create());
    if (!object) { qCritical() << component.errors(); return 1; }
    auto *root = qobject_cast<QQuickItem *>(object.get());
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
    root->setParentItem(nullptr);
    qInfo() << configurations << "native Qt/Silica layout configurations passed";
    return 0;
}
