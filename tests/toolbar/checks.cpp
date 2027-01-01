#include <cmath>
#include <tuple>

#include <QColor>
#include <QGuiApplication>
#include <QImage>
#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickItemGrabResult>
#include <QQuickWindow>
#include <QTest>

class ToolBarCheck final : public QObject
{
    Q_OBJECT

private slots:
    void nativeToolbars()
    {
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(QAVSI_TOOLBAR_IMPORT_PATH));
        engine.load(QUrl::fromLocalFile(QStringLiteral(QAVSI_TOOLBAR_FIXTURE)));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QTRY_VERIFY(window->property("iconsReady").toBool());
        auto *style = window->property("materialStyle").value<QObject *>();
        QVERIFY(style);
        const auto item = [&](const char *name) { return window->findChild<QQuickItem *>(QString::fromLatin1(name)); };
        const auto tokens = [&] { return style->property("tokens").value<QObject *>(); };
        const auto color = [&](const char *name) { return tokens()->property(name).value<QColor>(); };
        const auto background = [&](const char *name) {
            auto *control = item(name);
            return control ? control->property("background").value<QQuickItem *>() : nullptr;
        };
        const auto plate = [&](const char *name) {
            auto *parent = background(name);
            return parent ? parent->findChild<QQuickItem *>("material3.small.background") : nullptr;
        };
        const auto foreground = [&](const char *name) {
            return item(name)->property("contentItem").value<QQuickItem *>()->property("color").value<QColor>();
        };
        const auto grab = [&](QQuickItem *target) {
            auto capture = target->grabToImage();
            if (capture && QTest::qWaitFor([&] { return !capture->image().isNull(); }))
                return capture->image();
            return QImage{};
        };
        for (const bool dark : {false, true}) {
            window->setProperty("dark", dark);
            QTRY_COMPARE(tokens()->property("dark").toBool(), dark);
            for (const auto &[name, role] : {
                    std::pair{"standard", "surfaceContainer"},
                    std::pair{"vibrant", "primaryContainer"},
                    std::pair{"docked", "surfaceContainer"},
                    std::pair{"dockedVibrant", "primaryContainer"},
                    std::pair{"vertical", "primaryContainer"},
                    std::pair{"legacyCompactToolbar", "surfaceContainer"},
                    std::pair{"resized", "surfaceContainer"}}) {
                QVERIFY2(background(name), name);
                const bool compact = QString::fromLatin1(name) == QStringLiteral("legacyCompactToolbar");
                QTRY_VERIFY(item(name)->height() >= (compact ? 44 : 64));
                const auto picture = grab(background(name));
                QVERIFY2(!picture.isNull(), name);
                // Pixel from the empty top centre, not a synthetic preview.
                QCOMPARE(picture.pixelColor(picture.width() / 2, 2), color(role));
                const bool docked = QString::fromLatin1(name).startsWith(QStringLiteral("docked"));
                if (docked) {
                    QCOMPARE(item(name)->property("leftPadding").toReal(), 16.0);
                    QCOMPARE(item(name)->property("rightPadding").toReal(), 16.0);
                    QCOMPARE(picture.pixelColor(2, 2), color(role));
                } else {
                    QCOMPARE(item(name)->property("spacing").toReal(), 4.0);
                    // Measure the rendered round end at y=2. A fixed 28px
                    // radius or a square corner fails for the resized capsule.
                    const auto radius = qMin(picture.width(), picture.height()) / 2.0;
                    const auto offset = radius - std::sqrt(radius * radius - (radius - 2.5) * (radius - 2.5));
                    int firstOpaque = 0;
                    while (firstOpaque < picture.width() && picture.pixelColor(firstOpaque, 2) != color(role))
                        ++firstOpaque;
                    QVERIFY2(std::abs(firstOpaque - offset) <= 3.0, qPrintable(QStringLiteral("%1: %2 vs %3").arg(QString::fromLatin1(name)).arg(firstOpaque).arg(offset)));
                    QVERIFY2(picture.pixelColor(2, 2) != color(role), name);
                }
            }
            QCOMPARE(item("legacyCompactToolbar")->height(), 44.0);
            QCOMPARE(item("legacyCompactToolbar")->property("leftPadding").toReal(), 6.0);
            for (const auto &[name, role, textRole, radius] : {
                    std::tuple{"standardToggle", "secondaryContainer", "secondaryContainerForeground", 20.0},
                    std::tuple{"vibrantToggle", "surfaceContainer", "surfaceForeground", 20.0},
                    std::tuple{"filledAction", "primary", "primaryForeground", 20.0},
                    std::tuple{"standardFab", "secondaryContainer", "secondaryContainerForeground", 16.0},
                    std::tuple{"vibrantFab", "tertiaryContainer", "tertiaryContainerForeground", 16.0},
                    std::tuple{"raisedFab", "tertiaryContainer", "tertiaryContainerForeground", 16.0},
                    std::tuple{"raisedStandardFab", "secondaryContainer", "secondaryContainerForeground", 16.0},
                    std::tuple{"legacyFab", "primaryContainer", "primaryContainerForeground", 16.0},
                    std::tuple{"legacyToggle", "secondaryContainer", "secondaryContainerForeground", 12.0}}) {
                QTRY_VERIFY2(plate(name), name);
                QTRY_COMPARE(plate(name)->property("color").value<QColor>(), color(role));
                QCOMPARE(foreground(name), color(textRole));
                QCOMPARE(plate(name)->property("radius").toReal(), radius);
                auto rendered = grab(plate(name));
                QVERIFY(!rendered.isNull());
                QCOMPARE(rendered.pixelColor(rendered.width() / 2, 2), color(role));
            }
            // The raised illustration style is opt-in. The default canonical
            // toolbar FAB keeps the generated Material 3 level 1 token.
            for (const auto &[name, elevation] : {
                    std::pair{"standardFab", 1.0},
                    std::pair{"vibrantFab", 1.0},
                    std::pair{"raisedFab", 6.0},
                    std::pair{"raisedStandardFab", 6.0},
                    std::pair{"legacyFab", 6.0}}) {
                QVERIFY(item(name));
                QTRY_COMPARE(item(name)->height(), 56.0);
                const auto *shadow = item(name)->findChild<QObject *>("material3.elevation");
                QVERIFY2(shadow, name);
                QCOMPARE(shadow->property("baseElevation").toReal(), elevation);
            }
            QCOMPARE(foreground("standardAction"), color("surfaceVariantForeground"));
            QCOMPARE(foreground("vibrantAction"), color("primaryContainerForeground"));
            QCOMPARE(foreground("disabledToggle"), color("disabledLabel"));
            const auto screenshotDir = qEnvironmentVariable("QAVSI_TOOLBAR_SCREENSHOT_DIR");
            if (!screenshotDir.isEmpty())
                QVERIFY(window->grabWindow().save(screenshotDir + (dark ? "/toolbar-dark.png" : "/toolbar-light.png")));
        }
        auto *toggle = item("vibrantToggle");
        QTRY_COMPARE(toggle->height(), 40.0);
        window->setProperty("touchDensity", true);
        QTRY_COMPARE(toggle->height(), 48.0);
        QCOMPARE(plate("vibrantToggle")->height(), 40.0);
        auto *device = QTest::createTouchDevice();
        const auto pos = toggle->mapToScene(QPointF(toggle->width() / 2, 1)).toPoint();
        QTest::touchEvent(window, device).press(0, pos, window);
        QTest::touchEvent(window, device).release(0, pos, window);
        QTRY_COMPARE(window->property("activations").toInt(), 1);
        QVERIFY(!toggle->property("checked").toBool());
        QCOMPARE(foreground("vibrantToggle"), color("primaryContainerForeground"));
        const auto transparent = QColor(Qt::transparent);
        QCOMPARE(plate("vibrantToggle")->property("color").value<QColor>(), transparent);
        toggle->forceActiveFocus(Qt::TabFocusReason);
        QTRY_VERIFY(plate("vibrantToggle")->property("focusVisible").toBool());
        QTest::keyClick(window, Qt::Key_Space);
        QTRY_COMPARE(window->property("activations").toInt(), 2);
        QVERIFY(toggle->property("checked").toBool());
        const auto disabled = item("disabledToggle");
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, disabled->mapToScene(QPointF(disabled->width()/2, disabled->height()/2)).toPoint());
        QCOMPARE(window->property("activations").toInt(), 2);
        QVERIFY(disabled->property("checked").toBool());
        auto *action = item("standardAction");
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, action->mapToScene(QPointF(action->width()/2, action->height()/2)).toPoint());
        QTRY_COMPARE(window->property("activations").toInt(), 3);
    }
};
QTEST_MAIN(ToolBarCheck)
#include "checks.moc"
