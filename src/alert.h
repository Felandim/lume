#pragma once
#include <QGuiApplication>
#include <QDBusInterface>
#include <QDBusPendingReply>
#include <QIcon>
#include <QProcess>

inline QDBusPendingCall alert() {
    QDBusInterface service("org.freedesktop.Notifications", "/org/freedesktop/Notifications",
                           "org.freedesktop.Notifications");
    QVariantMap hints{{"desktop-entry", "io.lume.Timer"}, {"suppress-sound", true}};
    auto result = service.asyncCall("Notify", "Lume", uint(0), "io.lume.Timer",
                                    "Tempo esgotado", "Seu temporizador terminou.",
                                    QStringList{}, hints, 8000);
    auto *watch = new QDBusPendingCallWatcher(result, qApp);
    QObject::connect(watch, &QDBusPendingCallWatcher::finished, watch, [watch] {
        if (watch->isError()) qWarning() << watch->error();
        watch->deleteLater();
    });
    QProcess player;
    auto env = QProcessEnvironment::systemEnvironment();
    env.remove("LD_LIBRARY_PATH");
    player.setProcessEnvironment(env);
    player.setProgram("/usr/bin/pw-play");
    player.setArguments({"--volume=0.55", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"});
    if (!player.startDetached()) qWarning() << "PipeWire indisponível";
    return result;
}

