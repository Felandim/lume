#pragma once
#include <QGuiApplication>
#include <QDBusInterface>
#include <QDBusPendingReply>
#include <QIcon>
#include <QProcess>
#include <QFileInfo>

inline QDBusPendingCall alert() {
    QDBusInterface service("org.freedesktop.Notifications", "/org/freedesktop/Notifications",
                           "org.freedesktop.Notifications");
    // Sandboxed desktops can delegate playback to the notification server.
    QVariantMap hints{{"desktop-entry", QGuiApplication::desktopFileName()}, {"sound-name", "alarm-clock-elapsed"}};
    const QString sound = "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga";
    if (QFileInfo::exists(sound)) {
        QProcess player;
        auto env = QProcessEnvironment::systemEnvironment();
        env.remove("LD_LIBRARY_PATH");
        player.setProcessEnvironment(env);
        if (QFileInfo::exists("/usr/bin/pw-play")) {
            player.setProgram("/usr/bin/pw-play");
            player.setArguments({"--volume=0.55", sound});
        } else if (QFileInfo::exists("/usr/bin/paplay")) {
            player.setProgram("/usr/bin/paplay");
            player.setArguments({"--volume=36045", sound});
        }
        if (!player.program().isEmpty() && player.startDetached()) {
            hints.remove("sound-name");
            hints.insert("suppress-sound", true);
        }
    }
    auto result = service.asyncCall("Notify", "Lume", uint(0), QGuiApplication::desktopFileName(),
                                    "Tempo esgotado", "Seu temporizador terminou.",
                                    QStringList{}, hints, 8000);
    auto *watch = new QDBusPendingCallWatcher(result, qApp);
    QObject::connect(watch, &QDBusPendingCallWatcher::finished, watch, [watch] {
        if (watch->isError()) qWarning() << watch->error();
        watch->deleteLater();
    });
    return result;
}

