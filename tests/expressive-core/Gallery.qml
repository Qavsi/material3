pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Qt.labs.StyleKit as SK
import Qavsi.Icons.Material
import Qavsi.Material3.Style
import Qavsi.Material3.Theme

SK.ApplicationWindow {
    id: root
    visible: true
    width: 900
    height: 620
    property bool touchDensity: false
    property int activationCount: 0
    readonly property Material3Style materialStyle: Material3Style {
        themeName: "Light"
        reducedMotion: true
        lightTokens: Material3Theme { touchDensity: root.touchDensity }
    }
    SK.StyleKit.style: materialStyle
    SK.StyleKit.transitionsEnabled: false
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 12
        SK.Label { text: qsTr("Material 3 · controls"); font: root.materialStyle.tokens.headlineSmall }
        SK.Label { text: qsTr("Desktop and optional touch targets"); font: root.materialStyle.tokens.titleMedium }
        RowLayout {
            SK.Button {
                id: compact
                objectName: "compactButton"
                text: qsTr("Default")
                contentItem: Material3ButtonContent { control: compact }
                onClicked: root.activationCount++
            }
            SK.Button {
                id: iconButton
                objectName: "iconButton"
                SK.StyleVariation.variations: ["iconStandard", "iconSmall"]
                icon.name: "material:add"
                contentItem: Material3ButtonContent { control: iconButton }
            }
            SK.CheckBox { objectName: "checkBox"; text: qsTr("Check") }
            SK.RadioButton { objectName: "radioButton"; text: qsTr("Radio") }
            SK.Switch { objectName: "switchButton"; text: qsTr("Switch") }
            SK.Button {
                id: chip
                objectName: "chip"
                text: qsTr("Filter")
                checkable: true
                SK.StyleVariation.variations: ["chipFilter"]
                contentItem: Material3ChipContent { control: chip }
            }
        }
        SK.Label { text: qsTr("Expressive · opt-in sizes and shape"); font: root.materialStyle.tokens.titleMedium }
        RowLayout {
            spacing: 12
            SK.Button {
                id: medium
                objectName: "medium"
                text: qsTr("Medium")
                icon.name: "material:add"
                SK.StyleVariation.variations: ["buttonExpressiveMedium"]
                contentItem: Material3ButtonContent { control: medium }
            }
            SK.Button {
                id: large
                objectName: "large"
                text: qsTr("Large")
                icon.name: "material:add"
                SK.StyleVariation.variations: ["buttonExpressiveLargeSquare", "outline"]
                contentItem: Material3ButtonContent { control: large }
            }
            SK.Button {
                id: extraLarge
                objectName: "extraLarge"
                text: qsTr("XL")
                icon.name: "material:add"
                SK.StyleVariation.variations: ["buttonExpressiveExtraLarge", "filledTonal"]
                contentItem: Material3ButtonContent { control: extraLarge }
            }
        }
        SK.Label { text: qsTr("Connected filled fields"); font: root.materialStyle.tokens.titleMedium }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            SK.TextField { objectName: "connectedFirst"; Layout.fillWidth: true; placeholderText: qsTr("First name"); SK.StyleVariation.variations: ["textFieldConnectedFirst"] }
            SK.TextField { objectName: "connectedLast"; Layout.fillWidth: true; placeholderText: qsTr("Last name"); SK.StyleVariation.variations: ["textFieldConnectedLast"] }
        }
        Item { Layout.fillHeight: true }
    }
}
