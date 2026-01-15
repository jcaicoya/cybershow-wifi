#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>
#include "ControlRoomBackend.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    ControlRoomBackend backend;
    engine.rootContext()->setContextProperty("Backend", &backend);

    QTimer::singleShot(10000, &app, &QCoreApplication::quit);

    engine.loadFromModule("ControlRoom", "Main");

    return app.exec();
}
