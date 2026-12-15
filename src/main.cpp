#include "presets.h"
#include "countdown.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include "alert.h"

int main(int argc, char **argv) {
    QGuiApplication::setDesktopFileName("io.lume.Timer");
    QGuiApplication app(argc, argv);
    app.setApplicationName("Lume");
    app.setWindowIcon(QIcon(":/assets/io.lume.Timer.png"));
    Countdown clock;
    QObject::connect(&clock, &Countdown::elapsed, &app, alert);
    Presets presets;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("presets", &presets);
    engine.rootContext()->setContextProperty("countdown", &clock);
    engine.load(QUrl("qrc:/ui/Main.qml"));
    if (engine.rootObjects().isEmpty()) return 1;
    return app.exec();
}
