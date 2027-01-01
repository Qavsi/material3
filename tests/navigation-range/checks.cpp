#include <QGuiApplication>
#include <QAccessible>
#include <QDate>
#include <QDateTime>
#include <QDir>
#include <QImage>
#include <QQmlApplicationEngine>
#include <QLocale>
#include <QQuickItem>
#include <QQuickWindow>
#include <QTest>

class NavigationRangeTest : public QObject
{
    Q_OBJECT
private:
    QQmlApplicationEngine engine;
    QQuickWindow *window = nullptr;
    QObject *search = nullptr;
    QObject *range = nullptr;

    static QQuickItem *findVisual(QQuickItem *item, const QString &name)
    {
        if (item->objectName() == name)
            return item;
        for (auto *child : item->childItems()) {
            if (auto *found = findVisual(child, name))
                return found;
        }
        return nullptr;
    }
    QObject *find(const QString &name)
    {
        if (auto *object = window->findChild<QObject *>(name))
            return object;
        // ListView delegates can be only visual children of its content item.
        return findVisual(window->contentItem(), name);
    }
    void click(QQuickItem *item)
    {
        QVERIFY(item);
        const auto scene = item->mapToScene(QPointF(item->width() / 2, item->height() / 2));
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, scene.toPoint());
    }
    QDate date(QObject *object, const char *name)
    {
        const auto value = object->property(name);
        return value.toDateTime().date();
    }
    void show(const char *method, QObject *popup)
    {
        QVERIFY(QMetaObject::invokeMethod(window, method));
        QTRY_VERIFY(popup->property("opened").toBool());
    }
    void close(QObject *popup)
    {
        QVERIFY(QMetaObject::invokeMethod(popup, "close"));
        QTRY_VERIFY(!popup->property("opened").toBool());
    }

private slots:
    void initTestCase()
    {
        engine.addImportPath(QStringLiteral(QAVSI_IMPORT_PATH));
        engine.loadFromModule("Qavsi.Material3.NavigationRangeTest", "Scene");
        window = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QTest::qWait(100);
        search = find("test.search");
        range = find("test.range");
        QVERIFY(search);
        QVERIFY(range);
    }
    void searchKeyboardAndQuery()
    {
        auto *bar = find("test.searchBar");
        QVERIFY(bar);
        auto *entry = bar->property("searchEntry").value<QQuickItem *>();
        click(entry);
        QTRY_VERIFY(search->property("opened").toBool());
        QVERIFY(search->property("compact").toBool() == false);
        auto *editor = qobject_cast<QQuickItem *>(find("material3.search.input"));
        QVERIFY(editor);
        QTRY_VERIFY(editor->hasActiveFocus());
        auto *editorInterface = QAccessible::queryAccessibleInterface(editor);
        QVERIFY(editorInterface);
        QCOMPARE(editorInterface->role(), QAccessible::EditableText);
        QCOMPARE(editorInterface->text(QAccessible::Name), QStringLiteral("Search"));
        QTest::keyClick(window, Qt::Key_L);
        QTRY_COMPARE(window->property("edits").toInt(), 1);
        QTest::keyClick(window, Qt::Key_Return);
        QTRY_COMPARE(window->property("submissions").toInt(), 1);
        QTest::keyClick(window, Qt::Key_Down);
        QTRY_COMPARE(search->property("currentIndex").toInt(), 0);
        QTest::keyClick(window, Qt::Key_Down);
        QTRY_COMPARE(search->property("currentIndex").toInt(), 2);
        QTest::keyClick(window, Qt::Key_Return);
        QTRY_VERIFY(!search->property("opened").toBool());
        QCOMPARE(window->property("selectedResult").toInt(), 2);
        QCOMPARE(window->property("selectedText").toString(), QStringLiteral("Launch roadmap"));
        QTRY_VERIFY(entry->hasActiveFocus());
        show("openSearch", search);
        QTRY_VERIFY(find("material3.search.result.1"));
        auto *disabled = qobject_cast<QQuickItem *>(find("material3.search.result.1"));
        auto *pointerResult = qobject_cast<QQuickItem *>(find("material3.search.result.0"));
        QVERIFY(disabled);
        QVERIFY(pointerResult);
        auto *resultInterface = QAccessible::queryAccessibleInterface(pointerResult);
        QVERIFY(resultInterface);
        QCOMPARE(resultInterface->text(QAccessible::Name), QStringLiteral("Project brief, Documents"));
        click(disabled);
        QVERIFY(search->property("opened").toBool());
        click(pointerResult);
        QTRY_VERIFY(!search->property("opened").toBool());
        QCOMPARE(window->property("selectedResult").toInt(), 0);
        QTRY_VERIFY(entry->hasActiveFocus());
        show("openSearch", search);
        QTest::keyClick(window, Qt::Key_Escape);
        QTRY_VERIFY(!search->property("opened").toBool());
        QTRY_VERIFY(entry->hasActiveFocus());
    }
    void compactAndAppBar()
    {
        auto *bar = find("test.appbar");
        QVERIFY(bar);
        QCOMPARE(bar->property("expandedHeight").toReal(), 136.0);
        bar->setProperty("scrollOffset", 100);
        QTRY_COMPARE(bar->property("implicitHeight").toReal(), 64.0);
        QTRY_COMPARE(bar->property("height").toReal(), 64.0);
        QTRY_VERIFY(bar->property("compactTitle").toBool());
        bar->setProperty("scrollOffset", 0);
        window->resize(480, 720);
        show("openSearch", search);
        QTRY_VERIFY(search->property("compact").toBool());
        QCOMPARE(search->property("width").toReal(), 480.0);
        window->resize(820, 720);
        QTRY_VERIFY(!search->property("compact").toBool());
        QCOMPARE(search->property("width").toReal(), 560.0);
        close(search);
    }
    void searchResultPreservesCallerFocus()
    {
        auto *bar = find("test.searchBar");
        QVERIFY(bar);
        auto *entry = bar->property("searchEntry").value<QQuickItem *>();
        auto *destination = qobject_cast<QQuickItem *>(find("test.destination"));
        QVERIFY(entry && destination);
        window->setProperty("focusDestinationOnResult", true);
        for (const bool keyboard : {true, false}) {
            click(entry);
            QTRY_VERIFY(search->property("opened").toBool());
            if (keyboard) {
                QTest::keyClick(window, Qt::Key_Down);
                QTRY_COMPARE(search->property("currentIndex").toInt(), 0);
                QTest::keyClick(window, Qt::Key_Return);
            } else {
                QTRY_VERIFY(find("material3.search.result.0"));
                click(qobject_cast<QQuickItem *>(find("material3.search.result.0")));
            }
            QTRY_VERIFY(!search->property("opened").toBool());
            // The caller's focus must survive any queued popup restoration.
            QTest::qWait(100);
            QVERIFY(destination->hasActiveFocus());
            QVERIFY(!entry->hasActiveFocus());
        }
        window->setProperty("focusDestinationOnResult", false);
        click(entry);
        QTRY_VERIFY(search->property("opened").toBool());
        click(destination);
        QTRY_VERIFY(!search->property("opened").toBool());
        QTest::qWait(100);
        QVERIFY(destination->hasActiveFocus());
    }
    void appBarIntermediateAndWrappedTitle()
    {
        auto *bar = qobject_cast<QQuickItem *>(find("test.appbar"));
        QVERIFY(bar);
        auto *expanded = findVisual(bar, QStringLiteral("material3.appbar.expandedTitle"));
        auto *compact = findVisual(bar, QStringLiteral("material3.appbar.compactTitle"));
        QVERIFY(expanded && compact);
        QQuickItem *subtitle = nullptr;
        for (auto *child : expanded->parentItem()->childItems())
            if (child->property("text").toString() == bar->property("supportingText").toString())
                subtitle = child;
        QVERIFY(subtitle);
        const auto checkBounds = [&] {
            const bool compactTitle = bar->property("compactTitle").toBool();
            QVERIFY2(compact->isVisible() == compactTitle, "compact title visibility matches mode");
            QVERIFY2(expanded->isVisible() != compactTitle, "expanded title visibility matches mode");
            if (!compactTitle) {
                for (auto *label : {expanded, subtitle}) {
                    const auto top = label->mapToItem(bar, QPointF(0, 0)).y();
                    const auto bottom = label->mapToItem(bar, QPointF(0, label->height())).y();
                    QVERIFY2(top >= 64.0 && bottom <= bar->height() + 0.5,
                             qPrintable(QStringLiteral("title clipped at height %1 (%2..%3)")
                                            .arg(bar->height()).arg(top).arg(bottom)));
                }
                QVERIFY(expanded->mapToItem(bar, QPointF(0, expanded->height())).y()
                    <= subtitle->mapToItem(bar, QPointF(0, 0)).y() + 0.5);
            }
        };
        for (const int height : {136, 120, 108, 100, 96, 90, 88, 87, 64}) {
            bar->setProperty("scrollOffset", bar->property("expandedHeight").toReal() - height);
            QTRY_COMPARE(bar->height(), qreal(height));
            if (height == 136) QVERIFY(!bar->property("compactTitle").toBool());
            if (height == 64) QVERIFY(bar->property("compactTitle").toBool());
            checkBounds();
            if (QTest::currentTestFailed())
                return;
        }
        bar->setProperty("scrollOffset", 0);
        window->resize(420, 720);
        bar->setProperty("title", QStringLiteral("A long workspace document title that wraps to a second line"));
        // Both flexible type scales must have space for two wrapped lines
        // and a supporting label at the natural expanded height.
        for (const int variant : {1, 2}) { // MediumFlexible, LargeFlexible
            bar->setProperty("variant", variant);
            bar->setProperty("scrollOffset", 0);
            QTRY_COMPARE(expanded->property("lineCount").toInt(), 2);
            QTRY_COMPARE(bar->height(), bar->property("expandedHeight").toReal());
            QTRY_VERIFY(!bar->property("compactTitle").toBool());
            checkBounds();
            if (QTest::currentTestFailed())
                return;
            const qreal fullHeight = bar->height();
            for (const int offset : {10, 20, 30, 40, 60}) {
                bar->setProperty("scrollOffset", offset);
                QTRY_COMPARE(bar->height(), qMax(64.0, fullHeight - offset));
                checkBounds();
                if (QTest::currentTestFailed())
                    return;
            }
        }
        bar->setProperty("variant", 1);
        bar->setProperty("title", QStringLiteral("Project library"));
        bar->setProperty("scrollOffset", 0);
        window->resize(820, 720);
    }
    void dateRangeTransaction()
    {
        show("openRange", range);
        QVERIFY(range->property("selectionValid").toBool());
        QVERIFY(QMetaObject::invokeMethod(window, "selectDates"));
        QCOMPARE(date(range, "currentStart"), QDate(2026, 1, 18));
        QCOMPARE(date(range, "currentEnd"), QDate(2026, 1, 20));
        QCOMPARE(date(window, "startDate"), QDate(2026, 1, 5));
        QVERIFY(QMetaObject::invokeMethod(range, "reject"));
        QTRY_VERIFY(!range->property("opened").toBool());
        QCOMPARE(window->property("acceptedRanges").toInt(), 0);
        show("openRange", range);
        QCOMPARE(date(range, "currentStart"), QDate(2026, 1, 5));
        QVERIFY(QMetaObject::invokeMethod(window, "selectDates"));
        QVERIFY(QMetaObject::invokeMethod(range, "accept"));
        QTRY_COMPARE(window->property("acceptedRanges").toInt(), 1);
        QCOMPARE(date(window, "startDate"), QDate(2026, 1, 18));
        QCOMPARE(date(window, "endDate"), QDate(2026, 1, 20));
    }
    void invalidDraftAndTheme()
    {
        show("openRange", range);
        QVERIFY(QMetaObject::invokeMethod(window, "startInputMode"));
        auto *start = find("material3.date.startInput");
        QVERIFY(start);
        start->setProperty("text", QStringLiteral("not a date"));
        QTRY_VERIFY(!range->property("selectionValid").toBool());
        // Direct programmatic accept must not publish an invalid draft either.
        QVERIFY(QMetaObject::invokeMethod(range, "accept"));
        QTRY_VERIFY(!range->property("opened").toBool());
        QCOMPARE(window->property("acceptedRanges").toInt(), 1);
        show("openRange", range);
        QVERIFY(QMetaObject::invokeMethod(window, "startInputMode"));
        QTRY_VERIFY(range->property("selectionValid").toBool());
        auto *end = find("material3.date.endInput");
        QVERIFY(end);
        const auto format = start->property("inputDateFormat").toString();
        start->setProperty("text", QLocale("en_US").toString(QDate(2026, 2, 3), format));
        end->setProperty("text", QLocale("en_US").toString(QDate(2026, 2, 8), format));
        QTRY_VERIFY(range->property("selectionValid").toBool());
        QVERIFY(QMetaObject::invokeMethod(range, "accept"));
        QTRY_COMPARE(window->property("acceptedRanges").toInt(), 2);
        QCOMPARE(date(window, "startDate"), QDate(2026, 2, 3));
        QCOMPARE(date(window, "endDate"), QDate(2026, 2, 8));
        QVERIFY(QMetaObject::invokeMethod(window, "changeTheme"));
        QTest::qWait(50);
        show("openSearch", search);
        close(search);
    }
    void dateRangeBandRendering()
    {
        show("openRange", range);
        auto *tokens = range->property("tokens").value<QObject *>();
        QVERIFY(tokens);
        const auto ink = tokens->property("secondaryContainer").value<QColor>();
        QVERIFY(ink.isValid());
        QTest::qWait(60);
        const auto image = window->grabWindow();
        QVERIFY(!image.isNull());
        const auto dpr = image.devicePixelRatio();
        const QRect area(qRound(range->property("x").toReal() * dpr),
                         qRound(range->property("y").toReal() * dpr),
                         qRound(range->property("width").toReal() * dpr),
                         qRound(range->property("height").toReal() * dpr));
        const auto pickerImage = image.copy(area);
        int longest = 0;
        for (int y = 0; y < pickerImage.height(); ++y) {
            int run = 0;
            for (int x = 0; x < pickerImage.width(); ++x) {
                run = pickerImage.pixelColor(x, y) == ink ? run + 1 : 0;
                longest = qMax(longest, run);
            }
        }
        QVERIFY2(longest >= qRound(2 * tokens->property("pickerDaySize").toReal() * dpr),
                 "the interior selection paints a continuous range band across calendar days");
        close(range);
    }
    void capture()
    {
        const QString folder = qEnvironmentVariable("QAVSI_NAV_RANGE_CAPTURE");
        if (folder.isEmpty())
            return;
        QVERIFY(QDir(folder).exists());
        QVERIFY(window->grabWindow().save(QDir(folder).filePath("appbar.png")));
        show("openSearch", search);
        QTest::qWait(80);
        QVERIFY(window->grabWindow().save(QDir(folder).filePath("search.png")));
        close(search);
        show("openRange", range);
        QTest::qWait(80);
        QVERIFY(window->grabWindow().save(QDir(folder).filePath("date-range.png")));
        close(range);
    }
};
QTEST_MAIN(NavigationRangeTest)
#include "checks.moc"
