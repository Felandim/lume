#include "presets.h"
#include "countdown.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QFontDatabase>
#include <QDir>
#include "alert.h"

int main(int argc, char **argv) {
    QGuiApplication::setDesktopFileName(qEnvironmentVariable("LUME_DESKTOP_ID", "io.lume.Timer"));
    QGuiApplication app(argc, argv);
    app.setApplicationName("Lume");
    app.setWindowIcon(QIcon(":/assets/io.lume.Timer.png"));
    const QDir fonts(app.applicationDirPath() + "/../share/lume/fonts");
    for (const QString &font : fonts.entryList({"*.ttf", "*.otf"}, QDir::Files))
        QFontDatabase::addApplicationFont(fonts.absoluteFilePath(font));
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
