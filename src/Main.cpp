#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "ControlRoomBackend.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    ControlRoomBackend backend;
    engine.rootContext()->setContextProperty("Backend", &backend);

    engine.loadFromModule("ControlRoom", "Main");

    return app.exec();
}
