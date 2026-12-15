#include "../src/presets.h"
#include "../src/alert.h"
#include "../src/countdown.h"
#include <QtTest>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQuickItem>

class Checks : public QObject {
    Q_OBJECT
private slots:
    void bounds() {
        Countdown c;
        c.configure(-1);
        c.toggle();
        QVERIFY(!c.running());
        c.configure(360000);
        QCOMPARE(c.seconds(),359999);
    }
    void delayed() {
        Countdown c;
        QSignalSpy done(&c,&Countdown::elapsed);
        c.configure(3);
        c.toggle();
        QThread::msleep(1250);
        c.toggle();
        QVERIFY(c.paused());
        const int rest = c.milliseconds();
        QVERIFY(rest <= 1750 && rest > 1450);
        QTest::qWait(320);
        QCOMPARE(c.milliseconds(),rest);
        c.toggle();
        QThread::msleep(rest+70);
        QTRY_COMPARE(done.count(),1);
        QVERIFY(c.finished());
        c.refresh();
        QCOMPARE(done.count(),1);
        c.toggle();
        QVERIFY(c.running());
        c.reset();
        QCOMPARE(c.seconds(),3);
        QVERIFY(!c.running());
    }
    void persistence() {
        QTemporaryDir dir;
        const auto file = dir.filePath("timer.ini");
        {
            Presets store(file);
            QVERIFY(!store.add(0));
            QVERIFY(!store.add(1500));
            QVERIFY(store.add(42));
            QVERIFY(!store.add(42));
            QVERIFY(store.add(359999));
        }
        Presets loaded(file);
        QCOMPARE(loaded.values(),QList<int>({359999,42}));
        loaded.remove(42);
        QCOMPARE(Presets(file).values(),QList<int>({359999}));
    }
    void interface() {
        Countdown c;
        QTemporaryDir dir;
        Presets presets(dir.filePath("timer.ini"));
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("presets",&presets);
        engine.rootContext()->setContextProperty("countdown",&c);
        engine.load(QUrl::fromLocalFile(QDir::current().absoluteFilePath("ui/Main.qml")));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto w = qobject_cast<QQuickWindow*>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(w));
        QTest::qWait(400);
        w->grabWindow().save("build/preview.png");
        auto click = [w](int x,int y) {
            QTest::mouseClick(w,Qt::LeftButton,Qt::NoModifier,
                              QPointF(x*w->width()/450.,y*w->height()/640.).toPoint());
        };
        int i=0;
        for (int m : {1,5,10,15,25,60}) {
            click(58+66*i++,507);
            QCOMPARE(c.seconds(),m*60);
        }
        click(225,195);
        QCOMPARE(c.seconds(),3660);
        click(225,312);
        QCOMPARE(c.seconds(),3600);
        click(309,254);
        QTest::keyClick(w,Qt::Key_4);
        QTest::keyClick(w,Qt::Key_2);
        QTest::keyClick(w,Qt::Key_Return);
        QCOMPARE(c.seconds(),3642);
        click(230,580); QVERIFY(c.running());
        click(230,580); QVERIFY(c.paused());
        click(230,580); QVERIFY(c.running());
        click(60,580); QVERIFY(!c.running());
        QCOMPARE(c.seconds(),3642);
        click(225,453);
        QCOMPARE(presets.values(),QList<int>({3642}));
        click(58,507);
        QTest::qWait(120);
        w->grabWindow().save("build/row.png");
        click(226,453);
        QCOMPARE(c.seconds(),3642);
        w->grabWindow().save("build/saved.png");
        click(284,453);
        QTRY_VERIFY(presets.values().isEmpty());
        for (int value : {12, 123, 1234, 12345}) QVERIFY(presets.add(value));
        QTest::qWait(100);
        click(374,453);
        QTest::qWait(100);
        click(183,453);
        QCOMPARE(c.seconds(),123);
        auto normal = w->size();
        click(368,40);
        QTRY_COMPARE(w->visibility(),QWindow::Maximized);
        QTRY_VERIFY(w->width() > normal.width());
        QTest::qWait(350);
        w->grabWindow().scaledToWidth(850,Qt::SmoothTransformation).save("build/big.png");
        QTest::keyClick(w,Qt::Key_F11);
        QTRY_COMPARE(w->visibility(),QWindow::FullScreen);
        QTest::qWait(350);
        QTest::keyClick(w,Qt::Key_Escape);
        QTRY_COMPARE(w->visibility(),QWindow::Maximized);
        QTest::qWait(350);
        QTest::keyClick(w,Qt::Key_Escape);
        QTRY_COMPARE(w->visibility(),QWindow::Windowed);
        QTRY_COMPARE(w->size(),normal);
        QTest::qWait(240);
        click(284,40); QVERIFY(w->flags().testFlag(Qt::WindowStaysOnTopHint));
        if (qEnvironmentVariableIsSet("LUME_LIVE_TEST")) {
            QTest::qWait(250);
            if (QGuiApplication::platformName()=="xcb") {
                auto state = QProcess();
                state.start("xprop",{"-id",QString::number(w->winId()),"_NET_WM_STATE"});
                QVERIFY(state.waitForFinished());
                qInfo() << state.readAllStandardOutput();
            }
            c.configure(4);
            QSignalSpy frames(w,&QQuickWindow::frameSwapped);
            c.toggle();
            QTest::qWait(300);
            frames.clear();
            QElapsedTimer timer;
            timer.start();
            QTest::qWait(2000);
            qInfo() << "FPS" << frames.count()*1000./timer.elapsed();
            w->grabWindow().save("build/running.png");
            w->showMinimized();
            QTRY_VERIFY_WITH_TIMEOUT(c.finished(),2500);
            QDBusPendingReply<uint> result = alert();
            result.waitForFinished();
            QVERIFY2(result.isValid(),qPrintable(result.error().message()));
            qInfo() << "Alerta" << result.value();
            return;
        }
        c.configure(1);
        c.toggle();
        w->showMinimized();
        QTRY_VERIFY_WITH_TIMEOUT(c.finished(),1600);
    }
};
QTEST_MAIN(Checks)
#include "test.moc"
