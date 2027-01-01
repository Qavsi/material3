pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme

SK.StyleVariation {
    id: root
    required property Material3Style sourceStyle
    property Material3Theme tokens: sourceStyle.tokens
    required property var metrics
    property real containerWidth: metrics.defaultWidth
    property real pressedRadius: tokens.radiusSmall
    property real checkedRadius: tokens.radiusMedium
    readonly property real horizontalInset: Math.max(tokens.iconButtonInset,
        (tokens.minimumTargetSize - containerWidth) / 2)
    readonly property real verticalInset: Math.max(tokens.iconButtonInset,
        (tokens.minimumTargetSize - metrics.containerHeight) / 2)
    readonly property SmallButtonParameters parameters: SmallButtonParameters {
        tokens: root.tokens
        reduceMotion: root.sourceStyle.effectiveReducedMotion
        minimumIconSize: root.metrics.iconSize
        fillIconWhenChecked: true
    }
    control {
        padding: root.tokens.iconButtonPadding
        spacing: 0
        background {
            width: root.containerWidth
            height: root.metrics.containerHeight
            leftMargin: root.horizontalInset
            rightMargin: root.horizontalInset
            topMargin: root.verticalInset
            bottomMargin: root.verticalInset
            radius: root.metrics.containerHeight / 2
            data: root.parameters
        }
        pressed.background.radius: root.pressedRadius
        checked.background.radius: root.checkedRadius
        checked.pressed.background.radius: root.pressedRadius
    }
}
