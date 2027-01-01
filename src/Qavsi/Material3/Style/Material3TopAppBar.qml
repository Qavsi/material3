pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme

// Page title and navigation, distinct from the action-only floating toolbar.
SK.ToolBar {
    id: root
    enum Variant { Small, MediumFlexible, LargeFlexible, Search }
    property int variant: Material3TopAppBar.Small
    property string title: ""
    property string supportingText: ""
    property bool centerTitle: false
    property string searchText: qsTr("Search")
    property real scrollOffset: 0
    property alias navigationActions: navigationRow.data
    property alias actions: actionRow.data
    readonly property alias searchEntry: searchButton
    readonly property Material3Theme tokens: (SK.StyleKit.style as Material3Style)?.tokens ?? fallbackTokens
    readonly property Material3Theme fallbackTokens: Material3Theme {}
    readonly property bool flexible: variant === Material3TopAppBar.MediumFlexible
        || variant === Material3TopAppBar.LargeFlexible
    readonly property real expandedTextHeight: expandedTitle.implicitHeight
        + (supportingText.length > 0 ? expandedSupporting.implicitHeight : 0)
    // These Material heights are minima. Wrapped text may need more space.
    readonly property real expandedHeight: flexible ? Math.max(
        variant === Material3TopAppBar.MediumFlexible ? (supportingText.length > 0 ? 136 : 112)
            : (supportingText.length > 0 ? 152 : 120),
        64 + topPadding + bottomPadding + tokens.spacingSmall + expandedTextHeight) : 64
    readonly property bool compactTitle: !flexible || expandedContent.height < expandedTextHeight
    readonly property font expandedTitleFont: variant === Material3TopAppBar.LargeFlexible
        ? tokens.displaySmall
        : tokens.headlineMedium
    signal searchRequested()

    position: SK.ToolBar.Header
    implicitHeight: Math.max(64, expandedHeight - Math.max(0, scrollOffset))
    leftPadding: tokens.spacingSmall
    rightPadding: tokens.spacingSmall
    topPadding: 0
    bottomPadding: 0
    Accessible.name: title
    background: Rectangle {
        color: root.scrollOffset > 0 ? root.tokens.surfaceContainer : root.tokens.surface
    }
    contentItem: Item {
        clip: true
        RowLayout {
            id: topRow
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: Math.min(parent.height, 64)
            spacing: root.tokens.spacingSmall
            RowLayout { id: navigationRow; spacing: 0 }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ColumnLayout {
                    readonly property real balance: root.centerTitle
                        ? (root.mirrored ? navigationRow.width - actionRow.width : actionRow.width - navigationRow.width) : 0
                    x: Math.max(0, Math.min(parent.width, balance))
                    width: Math.max(0, parent.width - Math.abs(balance))
                    height: parent.height
                    visible: root.compactTitle && root.variant !== Material3TopAppBar.Search
                    spacing: 0
                    Item { Layout.fillHeight: true }
                    Text {
                        objectName: "material3.appbar.compactTitle"
                        Layout.fillWidth: true
                        text: root.title
                        color: root.tokens.surfaceForeground
                        font: root.tokens.titleLarge
                        horizontalAlignment: root.centerTitle ? Text.AlignHCenter : Text.AlignLeft
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: root.supportingText.length > 0
                        text: root.supportingText
                        font: root.tokens.labelMedium
                        color: root.tokens.surfaceVariantForeground
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        horizontalAlignment: root.centerTitle ? Text.AlignHCenter : Text.AlignLeft
                    }
                    Item { Layout.fillHeight: true }
                }
                SK.Button {
                    id: searchButton
                    objectName: "material3.appbar.searchEntry"
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    visible: root.variant === Material3TopAppBar.Search
                    height: Math.min(parent.height, root.tokens.searchHeight)
                    text: root.searchText
                    icon.name: "material:search"
                    font: root.tokens.bodyLarge
                    Accessible.name: text
                    SK.StyleVariation.variations: ["searchAppBarEntry"]
                    contentItem: Material3ButtonContent { control: searchButton }
                    onClicked: root.searchRequested()
                }
            }
            RowLayout { id: actionRow; spacing: 0 }
        }
        Item {
            id: expandedContent
            visible: root.flexible && !root.compactTitle
            anchors { top: topRow.bottom; left: parent.left; right: parent.right; bottom: parent.bottom
                leftMargin: root.tokens.spacingSmall; rightMargin: root.tokens.spacingSmall
                bottomMargin: root.tokens.spacingSmall }
            // Explicit width anchors keep the text's implicit height valid
            // even when the compact title temporarily hides this item.
            Text {
                id: expandedTitle
                objectName: "material3.appbar.expandedTitle"
                anchors { left: parent.left; right: parent.right
                    bottom: root.supportingText.length > 0 ? expandedSupporting.top : parent.bottom }
                text: root.title
                font: root.expandedTitleFont
                color: root.tokens.surfaceForeground
                horizontalAlignment: root.centerTitle ? Text.AlignHCenter : Text.AlignLeft
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
            Text {
                id: expandedSupporting
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                visible: root.supportingText.length > 0
                text: root.supportingText
                font: root.variant === Material3TopAppBar.LargeFlexible ? root.tokens.titleMedium : root.tokens.labelLarge
                horizontalAlignment: root.centerTitle ? Text.AlignHCenter : Text.AlignLeft
                color: root.tokens.surfaceVariantForeground
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }
    }
}
