#ifndef TUBEFISH_LINKROUTER_H
#define TUBEFISH_LINKROUTER_H

#include <QObject>

class LinkRouter : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
public:
    explicit LinkRouter(QObject *parent = nullptr) : QObject(parent) {}
    bool busy() const { return m_busy; }
    Q_INVOKABLE bool openBrowser(const QString &text);
    static int run(int argc, char **argv);
signals:
    void busyChanged();
    void browserOpened(bool ok);
private:
    bool m_busy = false;
};
#endif
