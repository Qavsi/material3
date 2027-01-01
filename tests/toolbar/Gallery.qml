pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Style
import Qavsi.Material3.Theme
import Qavsi.Icons.Material

SK.ApplicationWindow {
    id: root
    visible: true
    width: 520
    height: 600
    property bool dark: false
    property bool touchDensity: false
    property int activations: 0
    readonly property bool iconsReady: MaterialSymbols.ready && MaterialSymbols.contains("search")
    readonly property Material3Style materialStyle: Material3Style {
        themeName: root.dark ? "Dark" : "Light"
        reducedMotion: true
        lightTokens: Material3Theme { touchDensity: root.touchDensity }
        darkTokens: Material3Theme { dark: true; touchDensity: root.touchDensity }
    }
    SK.StyleKit.style: root.materialStyle
    SK.StyleKit.transitionsEnabled: false
    color: root.materialStyle.tokens.surface
    component ActionButton: SK.Button {
        id: action
        required property string symbol
        icon.name: "material:" + symbol
        Accessible.name: symbol
        display: SK.Button.IconOnly
        SK.StyleVariation.variations: ["toolBarAction"]
        contentItem: Material3ButtonContent { control: action }
        onClicked: root.activations++
    }
    component Fab: ActionButton {
        SK.StyleVariation.variations: ["toolBarFab"]
    }
    component VibrantAction: ActionButton {
        SK.StyleVariation.variations: ["toolBarActionVibrant"]
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8
        SK.ToolBar {
            id: standardBar
            objectName: "standard"
            Layout.alignment: Qt.AlignHCenter
            SK.StyleVariation.variations: ["floatingToolBar"]
            RowLayout {
                anchors.fill: parent
                spacing: standardBar.spacing
                ActionButton { objectName: "standardAction"; symbol: "videocam_off" }
                ActionButton { symbol: "mic" }
                ActionButton { objectName: "standardToggle"; symbol: "back_hand"; checkable: true; checked: true }
                ActionButton { symbol: "more_vert" }
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            SK.ToolBar {
                id: vibrantBar
                objectName: "vibrant"
                SK.StyleVariation.variations: ["floatingToolBarVibrant"]
                RowLayout {
                    anchors.fill: parent
                    spacing: vibrantBar.spacing
                    VibrantAction { objectName: "vibrantAction"; symbol: "search" }
                    VibrantAction { objectName: "vibrantToggle"; symbol: "back_hand"; checkable: true; checked: true }
                    VibrantAction { objectName: "disabledToggle"; symbol: "delete"; checkable: true; checked: true; enabled: false }
                    ActionButton { objectName: "filledAction"; symbol: "add"; SK.StyleVariation.variations: ["toolBarActionFilled"] }
                }
            }
            Fab { objectName: "vibrantFab"; symbol: "add"; SK.StyleVariation.variations: ["toolBarFabVibrant"] }
            Fab { objectName: "standardFab"; symbol: "add" }
            Fab { objectName: "raisedFab"; symbol: "add"; SK.StyleVariation.variations: ["toolBarFabVibrantRaised"] }
            Fab { objectName: "raisedStandardFab"; symbol: "add"; SK.StyleVariation.variations: ["toolBarFabRaised"] }
        }
        SK.ToolBar {
            objectName: "docked"
            Layout.fillWidth: true
            SK.StyleVariation.variations: ["dockedToolBar"]
            RowLayout {
                anchors.fill: parent
                ActionButton { symbol: "archive" }
                Item { Layout.fillWidth: true }
                ActionButton { symbol: "delete" }
            }
        }
        SK.ToolBar {
            objectName: "dockedVibrant"
            Layout.fillWidth: true
            SK.StyleVariation.variations: ["dockedToolBarVibrant"]
            RowLayout {
                anchors.fill: parent
                VibrantAction { symbol: "archive" }
                Item { Layout.fillWidth: true }
                VibrantAction { symbol: "delete" }
            }
        }
        SK.ToolBar {
            objectName: "legacyCompactToolbar"
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 120
            Layout.preferredHeight: 44
            leftPadding: 6
            rightPadding: 6
            topPadding: 4
            bottomPadding: 4
            SK.StyleVariation.variations: ["floatingToolBar"]
            ActionButton {
                anchors.centerIn: parent
                symbol: "search"
                width: 36
                height: 36
                SK.StyleVariation.variations: ["iconSmall", "iconStandard"]
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            SK.ToolBar {
                objectName: "vertical"
                Layout.preferredWidth: 64
                Layout.preferredHeight: 156
                SK.StyleVariation.variations: ["floatingToolBarVibrant"]
                ColumnLayout {
                    anchors.fill: parent
                    VibrantAction { Layout.alignment: Qt.AlignHCenter; symbol: "search" }
                    VibrantAction { Layout.alignment: Qt.AlignHCenter; symbol: "delete" }
                    Item { Layout.fillHeight: true }
                }
            }
            ActionButton { objectName: "legacyToggle"; symbol: "back_hand"; checked: true; checkable: true; SK.StyleVariation.variations: ["iconSmall", "iconTonalCheckable"] }
            Fab { objectName: "legacyFab"; symbol: "add"; SK.StyleVariation.variations: ["fab"] }
            SK.ToolBar {
                objectName: "resized"
                Layout.preferredWidth: 140
                Layout.preferredHeight: 90
                SK.StyleVariation.variations: ["floatingToolBar"]
                VibrantAction { anchors.centerIn: parent; symbol: "search" }
            }
        }
    }
}
