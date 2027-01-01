pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Basic
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme

// Native Tumbler owns drag scrolling and snapping; discrete input shares the selection request.
FocusScope {
    id: root
    property list<string> values
    property int currentIndex: 0
    property bool wrap: true
    property bool inputMode: false
    property string label: ""
    property bool ready: false
    property bool syncing: false
    property bool tapPending: false
    property int tapStartIndex: -1
    readonly property bool currentIndexValid: currentIndex >= 0 && currentIndex < values.length
    readonly property string currentText: currentIndexValid ? values[currentIndex] : ""
    readonly property bool inputAcceptable: !inputMode || values.indexOf(editor.text.trim()) >= 0
    readonly property Material3Theme tokens: (SK.StyleKit.style as Material3Style)?.tokens ?? fallbackTokens
    readonly property Material3Theme fallbackTokens: Material3Theme {}
    signal indexChangeRequested(int index)
    implicitWidth: 96
    // M3 ScrollField default 120dp viewport and 52dp item slot; neighboring rows are partially visible.
    implicitHeight: inputMode ? editor.implicitHeight : 120
    clip: true
    function requestIndex(index: int): void {
        if (enabled && index >= 0 && index < values.length && index !== currentIndex)
            indexChangeRequested(index)
    }
    function syncIndex(): void {
        if (currentIndexValid && currentIndex < tumbler.count && tumbler.currentIndex !== currentIndex) {
            syncing = true
            tumbler.currentIndex = currentIndex
            tumbler.positionViewAtIndex(currentIndex, Basic.Tumbler.Center)
            syncing = false
        }
    }
    function initializeWheel(): void {
        if (tumbler.count !== values.length) return
        if (currentIndexValid && currentIndex < tumbler.count) {
            syncing = true
            tumbler.currentIndex = currentIndex
            tumbler.positionViewAtIndex(currentIndex, Basic.Tumbler.Center)
            syncing = false
        }
        ready = true
    }
    function commitInput(): bool {
        const index = values.indexOf(editor.text.trim())
        if (!enabled || index < 0) return false
        requestIndex(index)
        editor.text = currentText
        return true
    }
    function focusInput(): void {
        if (inputMode) editor.forceActiveFocus(Qt.TabFocusReason)
        else tumbler.forceActiveFocus(Qt.TabFocusReason)
    }
    onCurrentIndexChanged: { syncIndex(); editor.text = currentText }
    onCurrentTextChanged: if (editor) editor.text = currentText
    onValuesChanged: { ready = false; Qt.callLater(initializeWheel) }
    onInputModeChanged: {
        if (inputMode) editor.text = currentText
        else syncIndex()
    }
    Component.onCompleted: { editor.text = currentText; Qt.callLater(initializeWheel) }

    Rectangle {
        anchors.fill: parent
        radius: root.tokens.radiusLarge
        color: root.enabled ? root.tokens.surfaceContainerLowest : root.tokens.disabledContainer
        border.width: tumbler.activeFocus && !root.inputMode ? root.tokens.focusRingWidth : 0
        border.color: root.tokens.primary
        visible: !root.inputMode
        Accessible.ignored: true
    }
    Basic.Tumbler {
        id: tumbler
        objectName: "material3.scrollField.tumbler"
        anchors.centerIn: parent
        width: parent.width
        height: 156
        visible: !root.inputMode
        model: root.values
        visibleItemCount: 3
        wrap: root.wrap && count > 1
        focus: !root.inputMode
        background: null
        wheelEnabled: false // The WheelHandler owns discrete wheel selection.
        Accessible.role: Accessible.SpinBox
        Accessible.name: root.label
        Accessible.description: root.currentText
        Accessible.onIncreaseAction: root.stepSelection(1, root.currentIndex)
        Accessible.onDecreaseAction: root.stepSelection(-1, root.currentIndex)
        Keys.onUpPressed: root.stepSelection(-1, root.currentIndex)
        Keys.onDownPressed: root.stepSelection(1, root.currentIndex)
        onCountChanged: { root.ready = false; Qt.callLater(root.initializeWheel) }
        onCurrentIndexChanged: if (root.ready && !root.syncing && !root.tapPending && visible && moving) root.requestIndex(currentIndex)
        onMovingChanged: if (!moving && !root.tapPending) {
            if (root.ready && !root.syncing && visible) root.requestIndex(currentIndex)
            root.syncIndex()
        }
        delegate: Item {
            id: option
            required property int index
            required property string modelData
            width: tumbler.width
            height: tumbler.height / tumbler.visibleItemCount
            Text {
                anchors.fill: parent
                text: option.modelData
                font: tumbler.currentIndex === option.index ? root.tokens.headlineSmall : root.tokens.titleMedium
                color: !tumbler.enabled ? root.tokens.disabledLabel : tumbler.currentIndex === option.index
                    ? root.tokens.surfaceForeground : root.tokens.outline
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                Accessible.ignored: true
            }
        }
    }
    // The two visible neighbor zones passively recognize taps; Tumbler retains drag and snap.
    function beginTap(): void {
        tapStartIndex = currentIndex
        tapPending = true
    }
    function endTap(): void {
        Qt.callLater(() => {
            tapPending = false
            if (!tumbler.moving) syncIndex()
        })
    }
    function stepSelection(delta: int, origin: int): void {
        if (!enabled || origin < 0 || origin >= values.length) return
        const next = origin + delta
        requestIndex(wrap ? ((next % values.length) + values.length) % values.length
            : Math.max(0, Math.min(values.length - 1, next)))
        syncIndex()
    }
    WheelHandler {
        property real pendingSteps: 0
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        enabled: root.enabled && !root.inputMode && root.ready && root.currentIndexValid
        onActiveChanged: if (!active) pendingSteps = 0
        onWheel: event => {
            // 120 angle units are one mouse notch; high-resolution scrolling
            // uses the native slot height and accumulates partial movement.
            pendingSteps += event.pixelDelta.y !== 0
                ? event.pixelDelta.y / (tumbler.height / tumbler.visibleItemCount)
                : event.angleDelta.y / 120
            const steps = Math.trunc(pendingSteps)
            if (steps !== 0) {
                pendingSteps -= steps
                root.stepSelection(-steps, root.currentIndex)
            }
        }
    }
    Item {
        anchors.top: parent.top
        anchors.left: parent.left; anchors.right: parent.right
        height: Math.max(0, (parent.height - tumbler.height / tumbler.visibleItemCount) / 2)
        z: 1
        visible: !root.inputMode
        TapHandler {
            gesturePolicy: TapHandler.DragThreshold
            onPressedChanged: if (pressed) root.beginTap(); else root.endTap()
            onTapped: {
                tumbler.forceActiveFocus(Qt.MouseFocusReason)
                root.stepSelection(-1, root.tapStartIndex)
            }
        }
    }
    Item {
        anchors.bottom: parent.bottom
        anchors.left: parent.left; anchors.right: parent.right
        height: Math.max(0, (parent.height - tumbler.height / tumbler.visibleItemCount) / 2)
        z: 1
        visible: !root.inputMode
        TapHandler {
            gesturePolicy: TapHandler.DragThreshold
            onPressedChanged: if (pressed) root.beginTap(); else root.endTap()
            onTapped: {
                tumbler.forceActiveFocus(Qt.MouseFocusReason)
                root.stepSelection(1, root.tapStartIndex)
            }
        }
    }
    SK.TextField {
        id: editor
        objectName: "material3.scrollField.input"
        anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        visible: root.inputMode
        SK.StyleVariation.variations: ["textFieldFilled"]
        horizontalAlignment: Text.AlignHCenter
        Accessible.name: root.label
        onAccepted: root.commitInput()
        onEditingFinished: if (root.inputAcceptable) root.commitInput()
    }
}
