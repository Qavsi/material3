// Copyright (c) 2026 Enes Alp
// SPDX-License-Identifier: MIT

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QTest>

// Starts an engine right after the one before it is gone, with no turn of the event loop between them.
// StyleKit crashes in the second one when a ComboBox of the first left rows that wait for deleteLater.
int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    for (const bool open : {false, true, false}) {
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(QAVSI_IMPORT_PATH));
        engine.loadData(R"(
import QtQuick
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Style

SK.ApplicationWindow {
    width: 400
    height: 300
    visible: true
    SK.StyleKit.style: Material3Style { }
    function openBox() { box.popup.open() }
    SK.ComboBox {
        id: box
        model: ["One", "Two"]
    }
}
)");
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
        if (!window || !QTest::qWaitForWindowExposed(window))
            return 1;
        // The kit replaces the native popup on the next turn of the event loop.
        QTest::qWait(50);
        if (open) {
            QMetaObject::invokeMethod(window, "openBox");
            QTest::qWait(300);
        }
    }
    return 0;
}
