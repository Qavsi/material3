pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme

// The caller supplies results/suggestions. Native Qt owns input, popup and focus.
SK.Popup {
    id: root
    property var results: []
    readonly property var rows: Array.isArray(results) ? results : []
    property alias query: editor.text
    property alias placeholderText: editor.placeholderText
    property string resultsLabel: qsTr("Search results")
    property string emptyText: qsTr("No results")
    property Item anchorItem
    property Item focusOrigin
    property bool restoreFocusOnClose: false
    readonly property alias searchField: editor
    readonly property int currentIndex: resultsList.currentIndex
    readonly property Material3Theme tokens: (SK.StyleKit.style as Material3Style)?.tokens ?? fallbackTokens
    readonly property Material3Theme fallbackTokens: Material3Theme {}
    readonly property bool compact: (parent?.width ?? 0) < tokens.appNavigationCompactBreakpoint
    signal queryEdited(string text)
    signal searchSubmitted(string text)
    signal resultActivated(int index, string text)

    parent: C.Overlay.overlay
    width: compact ? parent?.width ?? 0 : Math.min(560, Math.max(0, (parent?.width ?? 0) - tokens.spacingExtraLarge))
    height: compact ? parent?.height ?? 0 : Math.min(416, Math.max(0, (parent?.height ?? 0) - tokens.spacingExtraLarge))
    x: compact ? 0 : Math.max(tokens.spacingMedium, Math.min(
        (parent?.width ?? 0) - width - tokens.spacingMedium,
        anchorItem && parent ? anchorItem.mapToItem(parent, 0, 0).x : ((parent?.width ?? 0) - width) / 2))
    y: compact ? 0 : Math.max(tokens.spacingMedium, Math.min(
        (parent?.height ?? 0) - height - tokens.spacingMedium,
        anchorItem && parent ? anchorItem.mapToItem(parent, 0, 0).y : tokens.spacingMedium))
    modal: compact
    focus: true
    closePolicy: SK.Popup.CloseOnEscape | SK.Popup.CloseOnPressOutside
    padding: tokens.spacingSmall

    onOpened: editor.forceActiveFocus(Qt.PopupFocusReason)
    onResultsChanged: {
        if (!resultsList)
            return
        const resultFocused = resultsList.activeFocus || resultsList.currentItem?.activeFocus
        resultsList.currentIndex = -1
        if (opened && resultFocused)
            editor.forceActiveFocus(Qt.OtherFocusReason)
    }
    onAboutToShow: {
        resultsList.currentIndex = -1
        restoreFocusOnClose = false
        focusOrigin = anchorItem ?? parent?.Window.window?.activeFocusItem
    }
    onClosed: {
        const target = focusOrigin
        const restore = restoreFocusOnClose
        focusOrigin = null
        restoreFocusOnClose = false
        if (restore && target) {
            Qt.callLater(() => {
                const window = root.parent?.Window.window
                if (root.visible || !target || !target.visible || !target.enabled
                        || !window || target.Window.window !== window)
                    return
                const focused = window.activeFocusItem
                // Native closing can leave focus at the popup, overlay or
                // window root. Do not reclaim focus claimed by a caller's
                // activated-result destination (or another control).
                // ApplicationWindow.contentItem can be a child of Qt's
                // parentless scene root, which is another native fallback.
                if (focused?.parent && focused !== target && focused !== window.contentItem
                        && focused !== root.parent) {
                    let item = focused
                    while (item && item !== root.contentItem)
                        item = item.parent
                    if (!item)
                        return
                }
                target.forceActiveFocus(Qt.OtherFocusReason)
            })
        }
    }
    function dismiss(): void {
        restoreFocusOnClose = true
        close()
    }

    function resultText(index: int): string {
        const item = rows[index]
        return typeof item === "string" ? item : String(item?.text ?? "")
    }
    function resultEnabled(index: int): bool {
        return index >= 0 && index < rows.length && rows[index]?.enabled !== false
            && resultText(index).trim().length > 0
    }
    function moveResult(direction: int): void {
        let index = resultsList.currentIndex
        if (index < 0)
            index = direction > 0 ? -1 : rows.length
        for (index += direction; index >= 0 && index < rows.length; index += direction) {
            if (!resultEnabled(index))
                continue
            resultsList.currentIndex = index
            resultsList.positionViewAtIndex(index, ListView.Contain)
            Qt.callLater(() => {
                if (root.opened && resultsList.currentIndex === index && resultsList.currentItem)
                    resultsList.currentItem.forceActiveFocus(Qt.OtherFocusReason)
            })
            return
        }
        if (direction < 0) {
            resultsList.currentIndex = -1
            editor.forceActiveFocus(Qt.OtherFocusReason)
        }
    }
    function acceptResult(index: int): void {
        if (!resultEnabled(index))
            return
        const text = resultText(index)
        dismiss()
        resultActivated(index, text)
    }

    background: Rectangle {
        color: root.tokens.surfaceContainerHigh
        radius: root.compact ? 0 : root.tokens.radiusExtraLarge
    }
    contentItem: ColumnLayout {
        spacing: root.tokens.spacingSmall
        RowLayout {
            Layout.fillWidth: true
            spacing: root.tokens.spacingSmall
            SK.Button {
                id: back
                text: qsTr("Close search")
                display: SK.Button.IconOnly
                icon.name: "material:arrow_back"
                Accessible.name: text
                SK.StyleVariation.variations: ["iconSmall", "iconStandard"]
                contentItem: Material3ButtonContent { control: back }
                onClicked: root.dismiss()
                Keys.onEscapePressed: root.dismiss()
            }
            SK.TextField {
                id: editor
                objectName: "material3.search.input"
                Layout.fillWidth: true
                placeholderText: qsTr("Search")
                Accessible.name: placeholderText
                SK.StyleVariation.variations: ["searchField"]
                onActiveFocusChanged: { if (activeFocus) resultsList.currentIndex = -1 }
                onTextEdited: root.queryEdited(text)
                onAccepted: root.searchSubmitted(text)
                Keys.onDownPressed: root.moveResult(1)
                Keys.onUpPressed: root.moveResult(-1)
                Keys.onEscapePressed: root.dismiss()
            }
            SK.Button {
                id: clear
                text: qsTr("Clear query")
                display: SK.Button.IconOnly
                icon.name: "material:close"
                enabled: editor.text.length > 0
                Accessible.name: text
                SK.StyleVariation.variations: ["iconSmall", "iconStandard"]
                contentItem: Material3ButtonContent { control: clear }
                onClicked: {
                    editor.clear()
                    root.queryEdited(editor.text)
                    editor.forceActiveFocus(Qt.OtherFocusReason)
                }
                Keys.onEscapePressed: root.dismiss()
            }
        }
        SK.Label {
            Layout.fillWidth: true
            text: resultsList.count > 0 ? root.resultsLabel : root.emptyText
            font: root.tokens.labelLarge
            color: root.tokens.surfaceVariantForeground
            leftPadding: root.tokens.spacingMedium
        }
        ListView {
            id: resultsList
            objectName: "material3.search.results"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: root.rows
            currentIndex: -1
            keyNavigationEnabled: false
            boundsBehavior: Flickable.StopAtBounds
            Accessible.name: root.resultsLabel
            SK.ScrollBar.vertical: SK.ScrollBar {}
            delegate: SK.ItemDelegate {
                id: result
                objectName: "material3.search.result." + index
                required property int index
                required property var modelData
                width: ListView.view.width
                text: root.resultText(index)
                icon.name: String(modelData?.iconName ?? "")
                readonly property string supporting: String(modelData?.supportingText ?? "")
                enabled: root.resultEnabled(index)
                highlighted: index === resultsList.currentIndex
                Accessible.name: supporting.length > 0 ? text + ", " + supporting : text
                Accessible.selected: highlighted
                SK.StyleVariation.variations: [supporting.length > 0 ? "listTwoLine" : "listOneLine"]
                contentItem: Material3ListItemContent {
                    control: result
                    supportingText: result.supporting
                }
                onActiveFocusChanged: {
                    if (activeFocus)
                        resultsList.currentIndex = index
                }
                onClicked: root.acceptResult(index)
                Keys.onDownPressed: root.moveResult(1)
                Keys.onUpPressed: root.moveResult(-1)
                Keys.onReturnPressed: root.acceptResult(index)
                Keys.onEnterPressed: root.acceptResult(index)
                Keys.onEscapePressed: root.dismiss()
            }
        }
    }
}
