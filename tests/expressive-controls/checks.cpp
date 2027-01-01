#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QImage>
#include <QQuickItem>
#include <QQuickItemGrabResult>
#include <QQuickWindow>
#include <QScreen>
#include <QSignalSpy>
#include <QTest>
#include <QWheelEvent>

class ExpressiveControlsCheck final : public QObject
{
    Q_OBJECT
private slots:
    void nativeControls()
    {
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(QAVSI_EXPRESSIVE_IMPORT_PATH));
        engine.load(QUrl::fromLocalFile(QStringLiteral(QAVSI_EXPRESSIVE_FIXTURE)));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *button = window->findChild<QQuickItem *>("compactButton");
        QVERIFY(button);
        QTRY_COMPARE(button->height(), 40.0);
        auto *background = button->property("background").value<QQuickItem *>();
        QVERIFY(background);
        auto *initialScroll = window->findChild<QQuickItem *>("scrollField");
        QVERIFY(initialScroll);
        auto *initialWheel = initialScroll->findChild<QQuickItem *>("material3.scrollField.tumbler");
        QVERIFY(initialWheel);
        QTRY_COMPARE(initialWheel->property("currentIndex").toInt(), 1);
        QTRY_VERIFY(initialScroll->property("ready").toBool());
        QTest::qWait(300);
        QCOMPARE(window->property("hour").toInt(), 9);
        QCOMPARE(window->property("minute").toInt(), 30);
        auto *style = window->property("materialStyle").value<QObject *>();
        QVERIFY(style);
        auto *tokens = style->property("tokens").value<QObject *>();
        QVERIFY(tokens);
        const auto ink = tokens->property("primary").value<QColor>();
        const auto paint = [&] {
            auto capture = background->grabToImage();
            if (capture && QTest::qWaitFor([&] { return !capture->image().isNull(); }))
                return capture->image();
            return QImage{};
        };
        auto *xs = window->findChild<QQuickItem *>("xsIcon");
        QVERIFY(xs);
        QTRY_COMPARE(xs->height(), 40.0);
        QTRY_COMPARE(xs->width(), 40.0);
        auto *xsContent = xs->property("contentItem").value<QQuickItem *>();
        QVERIFY(xsContent);
        QCOMPARE(xsContent->property("iconWidth").toInt(), 20);
        QCOMPARE(xs->property("topInset").toInt(), 4);
        const auto desktopPaint = paint();
        QVERIFY(!desktopPaint.isNull());
        QCOMPARE(desktopPaint.pixelColor(desktopPaint.width() / 2, 1), ink);
        const auto screenshots = qEnvironmentVariable("QAVSI_EXPRESSIVE_SCREENSHOT_DIR");
        if (!screenshots.isEmpty())
            QVERIFY(window->grabWindow().save(screenshots + "/expressive-desktop.png"));
        window->setProperty("touchDensity", true);
        const QStringList touchNames{"compactButton", "iconButton", "xsIcon", "checkBox", "radioButton", "switchButton", "chip"};
        for (const auto &name : touchNames) {
            auto *item = window->findChild<QQuickItem *>(name);
            QVERIFY2(item, qPrintable(name));
            QTRY_VERIFY2(item->height() >= 48 && item->width() >= 48, qPrintable(name));
        }
        QCOMPARE(xs->property("topInset").toInt(), 8);
        const auto touchPaint = paint();
        QVERIFY(!touchPaint.isNull());
        const int paintInset = qRound(4 * touchPaint.devicePixelRatio());
        QVERIFY(touchPaint.pixelColor(touchPaint.width() / 2, 1) != ink);
        QCOMPARE(touchPaint.pixelColor(touchPaint.width() / 2, paintInset + 2), ink);
        QVERIFY(touchPaint.pixelColor(touchPaint.width() / 2, touchPaint.height() - 2) != ink);
        if (!screenshots.isEmpty())
            QVERIFY(window->grabWindow().save(screenshots + "/expressive-touch.png"));
        auto *device = QTest::createTouchDevice();
        const auto edge = button->mapToScene(QPointF(button->width() / 2, 1)).toPoint();
        QTest::touchEvent(window, device).press(0, edge, window);
        QTest::touchEvent(window, device).release(0, edge, window);
        QTRY_COMPARE(window->property("activationCount").toInt(), 1);
        button->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Space);
        QTRY_COMPARE(window->property("activationCount").toInt(), 2);
        const QList<QPair<QString, int>> expressive{{"medium", 56}, {"large", 96}, {"extraLarge", 136}};
        for (const auto &[name, expected] : expressive) {
            auto *item = window->findChild<QQuickItem *>(name);
            QVERIFY(item);
            QTRY_COMPARE(item->height(), qreal(expected));
            auto *content = item->property("contentItem").value<QQuickItem *>();
            QVERIFY(content);
            QCOMPARE(content->property("labelFont").value<QFont>().pixelSize(), expected == 56 ? 16 : expected == 96 ? 24 : 32);
        }
        auto *connectedFirst = window->findChild<QQuickItem *>("connectedFirst");
        auto *connectedLast = window->findChild<QQuickItem *>("connectedLast");
        QVERIFY(connectedFirst && connectedLast);
        connectedFirst->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_A);
        QCOMPARE(connectedFirst->property("text").toString(), QStringLiteral("a"));
        connectedLast->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_B);
        QCOMPARE(connectedLast->property("text").toString(), QStringLiteral("b"));
        auto *scroll = window->findChild<QQuickItem *>("scrollField");
        QVERIFY(scroll);
        auto *wheel = scroll->findChild<QQuickItem *>("material3.scrollField.tumbler");
        QVERIFY(wheel);
        wheel->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Down);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 2);
        window->setProperty("scrollIndex", 4);
        QTRY_COMPARE(wheel->property("currentIndex").toInt(), 4);
        QTest::keyClick(window, Qt::Key_Down);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 0);
        QTRY_VERIFY(!wheel->property("moving").toBool());
        QTest::qWait(400);
        const auto nextRow = scroll->mapToScene(QPointF(scroll->width() / 2, 110)).toPoint();
        QSignalSpy tapRequests(scroll, SIGNAL(indexChangeRequested(int)));
        QVERIFY(tapRequests.isValid());
        QVERIFY2(window->screen()->geometry().contains(window->mapToGlobal(nextRow)), "Synthetic touch point must be inside the platform screen");
        auto *wheelDevice = QTest::createTouchDevice();
        auto tap = QTest::touchEvent(window, wheelDevice, false);
        tap.press(0, nextRow, window).commit();
        QTest::qWait(40);
        tap.release(0, nextRow, window).commit();
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 1);
        QCOMPARE(tapRequests.size(), 1);
        QCOMPARE(tapRequests.first().first().toInt(), 1);
        // A slow native swipe over one 52px slot must also change the selection.
        const auto center = scroll->mapToScene(QPointF(scroll->width() / 2, 60)).toPoint();
        auto swipe = QTest::touchEvent(window, wheelDevice, false);
        swipe.press(0, center, window).commit();
        QTest::qWait(40);
        for (int dy : {16, 32, 52}) {
            swipe.move(0, center - QPoint(0, dy), window).commit();
            QTest::qWait(60);
        }
        swipe.release(0, center - QPoint(0, 52), window).commit();
        QTRY_VERIFY(!wheel->property("moving").toBool());
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 2);
        scroll->setProperty("inputMode", true);
        auto *editor = scroll->findChild<QQuickItem *>("material3.scrollField.input");
        QVERIFY(editor);
        editor->setProperty("text", "30");
        editor->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Return);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 2);
        editor->setProperty("text", "invalid");
        QTest::keyClick(window, Qt::Key_Return);
        QCOMPARE(window->property("scrollIndex").toInt(), 2);
        QVERIFY(!scroll->property("inputAcceptable").toBool());
        auto *time = window->findChild<QQuickItem *>("timePicker");
        QVERIFY(time);
        auto *hours = time->findChild<QQuickItem *>("material3.time.scrollHours");
        QVERIFY(hours);
        auto *hourWheel = hours->findChild<QQuickItem *>("material3.scrollField.tumbler");
        QVERIFY(hourWheel);
        hourWheel->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Down);
        QTRY_COMPARE(window->property("hour").toInt(), 10);
        time->setProperty("use24Hour", false);
        window->setProperty("hour", 23);
        QTRY_COMPARE(hourWheel->property("currentIndex").toInt(), 10);
        QTRY_VERIFY(hours->property("ready").toBool());
        hourWheel->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Down);
        QTRY_COMPARE(window->property("hour").toInt(), 12);
        time->setProperty("displayMode", 1);
        QCOMPARE(time->property("displayMode").toInt(), 1);
        time->setProperty("displayMode", 2);
        QCOMPARE(time->property("displayMode").toInt(), 2);
    }
    void scrollFieldInputFollowsModel()
    {
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(QAVSI_EXPRESSIVE_IMPORT_PATH));
        engine.load(QUrl::fromLocalFile(QStringLiteral(QAVSI_EXPRESSIVE_FIXTURE)));
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *scroll = window->findChild<QQuickItem *>("scrollField");
        QVERIFY(scroll);
        scroll->setProperty("inputMode", true);
        auto *editor = scroll->findChild<QQuickItem *>("material3.scrollField.input");
        QVERIFY(editor);
        QTRY_COMPARE(editor->property("text").toString(), QStringLiteral("20"));
        window->setProperty("scrollValues", QStringList{"a", "b", "c"});
        QTRY_COMPARE(scroll->property("currentIndex").toInt(), 1);
        QTRY_COMPARE(scroll->property("currentText").toString(), QStringLiteral("b"));
        QTRY_COMPARE(editor->property("text").toString(), QStringLiteral("b"));
        QVERIFY(scroll->property("inputAcceptable").toBool());
        // A model update that leaves the selected text unchanged does not
        // discard an in-progress draft. A new authoritative selection does.
        editor->setProperty("text", QStringLiteral("draft"));
        window->setProperty("scrollValues", QStringList{"x", "b", "z"});
        QCOMPARE(editor->property("text").toString(), QStringLiteral("draft"));
        QVERIFY(!scroll->property("inputAcceptable").toBool());
        window->setProperty("scrollIndex", 2);
        QTRY_COMPARE(editor->property("text").toString(), QStringLiteral("z"));
        QVERIFY(scroll->property("inputAcceptable").toBool());
        window->setProperty("scrollValues", QStringList{});
        QTRY_VERIFY(editor->property("text").toString().isEmpty());
        QVERIFY(!scroll->property("inputAcceptable").toBool());
    }
    void scrollFieldWheelEvents()
    {
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(QAVSI_EXPRESSIVE_IMPORT_PATH));
        engine.load(QUrl::fromLocalFile(QStringLiteral(QAVSI_EXPRESSIVE_FIXTURE)));
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *scroll = window->findChild<QQuickItem *>("scrollField");
        QVERIFY(scroll);
        QTRY_VERIFY(scroll->property("ready").toBool());
        auto *tumbler = scroll->findChild<QQuickItem *>("material3.scrollField.tumbler");
        QVERIFY(tumbler);
        QTRY_COMPARE(tumbler->property("currentIndex").toInt(), 1);
        QSignalSpy requests(scroll, SIGNAL(indexChangeRequested(int)));
        QVERIFY(requests.isValid());
        const auto sendWheel = [&](int angle, int pixels = 0) {
            const QPointF pos = scroll->mapToScene(QPointF(scroll->width() / 2, scroll->height() / 2));
            QWheelEvent event(pos, window->mapToGlobal(pos.toPoint()), QPoint(0, pixels), QPoint(0, angle),
                              Qt::NoButton, Qt::NoModifier, Qt::NoScrollPhase, false);
            QCoreApplication::sendEvent(window, &event);
        };
        sendWheel(-120);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 2);
        QTRY_COMPARE(tumbler->property("currentIndex").toInt(), 2);
        QCOMPARE(requests.size(), 1);
        sendWheel(240);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 0);
        QCOMPARE(requests.size(), 2);
        sendWheel(120);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 4);
        QCOMPARE(requests.size(), 3);
        scroll->setProperty("wrap", false);
        QTRY_VERIFY(!tumbler->property("wrap").toBool());
        sendWheel(-120);
        QTest::qWait(150);
        QCOMPARE(window->property("scrollIndex").toInt(), 4);
        QCOMPARE(requests.size(), 3);
        sendWheel(120);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 3);
        QCOMPARE(requests.size(), 4);
        // High-resolution wheel and trackpad-style partial events accumulate
        // into one selection rather than issuing two requests.
        sendWheel(60);
        QCOMPARE(requests.size(), 4);
        sendWheel(60);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 2);
        QCOMPARE(requests.size(), 5);
        sendWheel(0, -26);
        QCOMPARE(requests.size(), 5);
        sendWheel(0, -26);
        QTRY_COMPARE(window->property("scrollIndex").toInt(), 3);
        QCOMPARE(requests.size(), 6);
        window->setProperty("scrollIndex", 0);
        QTRY_COMPARE(tumbler->property("currentIndex").toInt(), 0);
        sendWheel(120);
        QTest::qWait(150);
        QCOMPARE(window->property("scrollIndex").toInt(), 0);
        QCOMPARE(requests.size(), 6);
        scroll->setEnabled(false);
        sendWheel(-120);
        QTest::qWait(150);
        QCOMPARE(requests.size(), 6);
        scroll->setEnabled(true);
        scroll->setProperty("inputMode", true);
        sendWheel(-120);
        QTest::qWait(150);
        QCOMPARE(requests.size(), 6);
    }
};
QTEST_MAIN(ExpressiveControlsCheck)
#include "checks.moc"
