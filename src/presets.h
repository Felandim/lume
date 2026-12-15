#pragma once
#include <QObject>
#include <QSettings>

class Presets final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QList<int> values READ values NOTIFY changed)
    QSettings settings;
    QList<int> saved;
    static bool custom(int seconds) {
        static const QList<int> fixed{60,300,600,900,1500,3600};
        return seconds > 0 && seconds < 360000 && !fixed.contains(seconds);
    }
    void persist() {
        QStringList data;
        for (auto seconds : saved) data.append(QString::number(seconds));
        settings.setValue("presets",data);
        settings.sync();
        emit changed();
    }
public:
    explicit Presets(const QString &file = {}) :
        settings(file.isEmpty() ? QSettings(QSettings::IniFormat,QSettings::UserScope,"Lume","Timer").fileName() : file,
                 QSettings::IniFormat) {
        for (const auto &item : settings.value("presets").toStringList()) {
            int seconds = item.toInt();
            if (custom(seconds) && !saved.contains(seconds)) saved.append(seconds);
        }
    }
    QList<int> values() const { return saved; }
    Q_INVOKABLE bool add(int seconds) {
        if (!custom(seconds) || saved.contains(seconds)) return false;
        saved.prepend(seconds);
        persist();
        return true;
    }
    Q_INVOKABLE void remove(int seconds) {
        if (saved.removeOne(seconds)) persist();
    }
signals:
    void changed();
};
