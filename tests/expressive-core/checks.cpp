#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QImage>
#include <QQuickItem>
#include <QQuickItemGrabResult>
#include <QQuickWindow>
#include <QScreen>
#include <QTest>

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
        const auto desktopPaint = paint();
        QVERIFY(!desktopPaint.isNull());
        QCOMPARE(desktopPaint.pixelColor(desktopPaint.width() / 2, 1), ink);
        const auto screenshots = qEnvironmentVariable("QAVSI_EXPRESSIVE_SCREENSHOT_DIR");
        if (!screenshots.isEmpty())
            QVERIFY(window->grabWindow().save(screenshots + "/expressive-desktop.png"));
        window->setProperty("touchDensity", true);
        const QStringList touchNames{"compactButton", "iconButton", "checkBox", "radioButton", "switchButton", "chip"};
        for (const auto &name : touchNames) {
            auto *item = window->findChild<QQuickItem *>(name);
            QVERIFY2(item, qPrintable(name));
            QTRY_VERIFY2(item->height() >= 48 && item->width() >= 48, qPrintable(name));
        }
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
    }
};
QTEST_MAIN(ExpressiveControlsCheck)
#include "checks.moc"
