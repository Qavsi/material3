pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme
import "Material3ButtonRecipe.js" as Recipe

SK.StyleVariation {
    id: root
    required property Material3Style sourceStyle
    property Material3Theme tokens: sourceStyle.tokens
    required property real paintHeight
    required property real minimumIconSize
    required property real pressedRadius
    property real horizontalPadding: tokens.smallHorizontalPadding
    property real cornerRadius: paintHeight / 2
    property real contentSpacing: tokens.smallSpacing
    property bool useLabelFont: false
    property font labelFont: tokens.labelLarge
    property real outlineWidth: 0
    readonly property SmallButtonParameters parameters: SmallButtonParameters {
        tokens: root.tokens
        reduceMotion: root.sourceStyle.effectiveReducedMotion
        minimumIconSize: root.minimumIconSize
        paintHeight: root.paintHeight
        useLabelFont: root.useLabelFont
        labelFont: root.labelFont
        outlineWidth: root.outlineWidth
    }
    control {
        spacing: root.contentSpacing
        leftPadding: root.horizontalPadding
        rightPadding: root.horizontalPadding
        topPadding: 0
        bottomPadding: 0
        background {
            width: Recipe.minimumWidth
            height: Math.max(root.tokens.minimumTargetSize, root.paintHeight)
            radius: root.cornerRadius
            data: root.parameters
        }
        pressed.background.radius: root.pressedRadius
    }
}
