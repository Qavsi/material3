pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme
import Qavsi.Material3.Style

Column {
    id: root
    objectName: "comparison.otherControls"
    required property Material3Theme tokens
    property int quantity: 3
    property string notes: ""
    spacing: tokens.spacingLarge
    DemoCard {
        width: parent.width
        title: qsTr("Number stepper")
        tokens: root.tokens
        RowLayout {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.tokens.spacingMedium
            SK.Label { objectName: "comparison.spinBox.label"; text: qsTr("Quantity"); font: root.tokens.bodyLarge }
            SK.SpinBox {
                id: quantity
                objectName: "comparison.spinBox"
                from: 0; to: 9
                wrap: true
                editable: true
                value: root.quantity
                onValueModified: root.quantity = value
                Accessible.name: qsTr("Quantity")
            }
            SK.SpinBox { value: 3; enabled: false; Accessible.name: qsTr("Disabled quantity") }
        }
    }
    DemoCard {
        width: parent.width
        title: qsTr("Text areas")
        tokens: root.tokens
        Column {
            width: parent.width
            spacing: root.tokens.spacingMedium
            SK.TextArea {
                objectName: "comparison.textArea"
                width: parent.width
                height: Math.max(implicitHeight, root.tokens.textFieldHeight + root.tokens.bodyLargeLineHeight * 2)
                placeholderText: qsTr("Notes")
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                text: root.notes
                onTextChanged: root.notes = text
                Accessible.name: qsTr("Notes")
            }
            SK.TextArea {
                objectName: "comparison.textArea.filled"
                width: parent.width
                placeholderText: qsTr("Filled notes")
                text: qsTr("Multiple lines\nNative text editing")
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                SK.StyleVariation.variations: ["textAreaFilled"]
                Accessible.name: qsTr("Filled notes")
            }
        }
    }
    DemoCard {
        width: parent.width
        title: qsTr("Dividers and docked toolbar")
        tokens: root.tokens
        ColumnLayout {
            width: parent.width
            SK.Label { text: qsTr("Full-width divider") }
            SK.ToolSeparator {
                objectName: "comparison.divider.full"
                orientation: Qt.Horizontal
                Layout.fillWidth: true
            }
            SK.Label { text: qsTr("Inset divider") }
            SK.ToolSeparator {
                objectName: "comparison.divider.inset"
                orientation: Qt.Horizontal
                Layout.fillWidth: true
                SK.StyleVariation.variations: ["insetDivider"]
            }
            SK.MenuSeparator {
                objectName: "comparison.divider.menu"
                Layout.fillWidth: true
            }
            SK.ToolBar {
                objectName: "comparison.toolbar.docked"
                Layout.fillWidth: true
                SK.StyleVariation.variations: ["dockedToolBar"]
                RowLayout {
                    anchors.fill: parent
                    spacing: root.tokens.spacingSmall
                    SK.Button { text: qsTr("Edit"); SK.StyleVariation.variations: ["ghost"] }
                    SK.ToolSeparator {
                        objectName: "comparison.divider.vertical"
                        orientation: Qt.Vertical
                        Layout.fillHeight: true
                    }
                    SK.Button { text: qsTr("Preview"); SK.StyleVariation.variations: ["ghost"] }
                    Item { Layout.fillWidth: true }
                }
            }
        }
    }
    component ToolbarIcon: SK.Button {
        id: action
        required property string symbol
        icon.name: "material:" + symbol
        display: SK.Button.IconOnly
        Accessible.name: symbol
        SK.StyleVariation.variations: ["toolBarAction"]
        contentItem: Material3ButtonContent { control: action }
    }
    DemoCard {
        width: parent.width
        title: qsTr("Floating toolbar · standard and vibrant raised FAB")
        tokens: root.tokens
        ColumnLayout {
            width: parent.width
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                SK.ToolBar {
                    id: standardBar
                    SK.StyleVariation.variations: ["floatingToolBar"]
                    RowLayout {
                        anchors.fill: parent
                        spacing: standardBar.spacing
                        ToolbarIcon { symbol: "videocam_off" }
                        ToolbarIcon { symbol: "mic" }
                        ToolbarIcon { symbol: "back_hand"; checkable: true; checked: true }
                        ToolbarIcon { symbol: "more_vert" }
                    }
                }
                ToolbarIcon { symbol: "add"; SK.StyleVariation.variations: ["toolBarFab"] }
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                SK.ToolBar {
                    id: vibrantBar
                    SK.StyleVariation.variations: ["floatingToolBarVibrant"]
                    RowLayout {
                        anchors.fill: parent
                        spacing: vibrantBar.spacing
                        ToolbarIcon { symbol: "search"; SK.StyleVariation.variations: ["toolBarActionVibrant"] }
                        ToolbarIcon { symbol: "archive"; SK.StyleVariation.variations: ["toolBarActionVibrant"] }
                        ToolbarIcon { symbol: "format_bold"; checkable: true; checked: true; SK.StyleVariation.variations: ["toolBarActionVibrant"] }
                        ToolbarIcon { symbol: "more_vert"; SK.StyleVariation.variations: ["toolBarActionVibrant"] }
                    }
                }
                ToolbarIcon { symbol: "add"; SK.StyleVariation.variations: ["toolBarFabVibrantRaised"] }
            }
        }
    }
    DemoCard {
        width: parent.width
        title: qsTr("Bottom sheets")
        tokens: root.tokens
        RowLayout {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.tokens.spacingSmall
            SK.Button {
                objectName: "comparison.bottomSheet.modal.open"
                text: qsTr("Modal")
                onClicked: { standardSheet.close(); sheet.open() }
            }
            SK.Button {
                objectName: "comparison.bottomSheet.standard.open"
                text: qsTr("Standard")
                SK.StyleVariation.variations: ["filledTonal"]
                onClicked: { sheet.close(); standardSheet.open() }
            }
        }
    }
    component SheetContents: Column {
        id: sheetContents
        required property Material3BottomSheet host
        width: host.availableWidth
        padding: root.tokens.spacingLarge
        spacing: root.tokens.spacingLarge
        SK.Label { objectName: sheetContents.host.objectName + ".heading"; text: sheetContents.host.modal ? qsTr("Share your notes") : qsTr("Standard bottom sheet"); font: root.tokens.titleLarge }
        SK.Label {
            width: parent.width - parent.leftPadding - parent.rightPadding
            wrapMode: Text.Wrap
            text: qsTr("Native Drawer gestures, dismissal and focus; Material3 surface and motion.")
            font: root.tokens.bodyLarge
        }
        SK.Button {
            objectName: sheetContents.host.objectName + ".close"
            SK.StyleVariation.variations: ["ghost"]
            text: qsTr("Close")
            onClicked: sheetContents.host.close()
        }
    }
    Material3BottomSheet {
        id: sheet
        objectName: "comparison.bottomSheet"
        modal: true
        SheetContents { host: sheet }
    }
    Material3BottomSheet {
        id: standardSheet
        objectName: "comparison.bottomSheet.standard"
        modal: false
        SheetContents { host: standardSheet }
    }
}
