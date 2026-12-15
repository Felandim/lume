#pragma once
#include <QObject>
#include <QTimer>
#include <ctime>

class Countdown final : public QObject {
    Q_OBJECT
    Q_PROPERTY(int seconds READ seconds NOTIFY changed)
    Q_PROPERTY(int duration READ duration NOTIFY changed)
    Q_PROPERTY(int milliseconds READ milliseconds NOTIFY changed)
    Q_PROPERTY(bool running READ running NOTIFY changed)
    Q_PROPERTY(bool paused READ paused NOTIFY changed)
    Q_PROPERTY(bool finished READ finished NOTIFY changed)
    enum State { Ready, Active, Paused, Done };
    State state = Ready;
    int total = 1500, left = total * 1000;
    qint64 deadline = 0;
    QTimer wake;
    // Linux monotonic clock including time in suspend.
    static qint64 now() {
        timespec t{};
        clock_gettime(CLOCK_BOOTTIME, &t);
        return t.tv_sec * 1000LL + t.tv_nsec / 1000000;
    }
    void sync() {
        if (!running()) return;
        left = int(qMax<qint64>(0, deadline - now()));
        if (!left) {
            state = Done;
            wake.stop();
            emit changed();
            emit elapsed();
            return;
        }
        wake.start((left - 1) % 1000 + 1);
        emit changed();
    }
public:
    Countdown() {
        wake.setTimerType(Qt::PreciseTimer);
        wake.setSingleShot(true);
        connect(&wake, &QTimer::timeout, this, &Countdown::sync);
    }
    int seconds() const { return (left + 999) / 1000; }
    int duration() const { return total; }
    int milliseconds() const { return left; }
    bool running() const { return state == Active; }
    bool paused() const { return state == Paused; }
    bool finished() const { return state == Done; }
    Q_INVOKABLE void configure(int value) {
        if (running() || paused()) return;
        total = qBound(0, value, 359999);
        reset();
    }
    Q_INVOKABLE void reset() {
        wake.stop();
        state = Ready;
        left = total * 1000;
        emit changed();
    }
    Q_INVOKABLE void refresh() { sync(); }
    Q_INVOKABLE void toggle() {
        if (!total) return;
        if (running()) {
            sync();
            if (finished()) return;
            wake.stop();
            state = Paused;
            emit changed();
        } else {
            if (finished()) left = total * 1000;
            deadline = now() + left;
            state = Active;
            sync();
        }
    }
signals:
    void changed();
    void elapsed();
};
