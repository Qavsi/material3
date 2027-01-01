pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme

// Ported from Merce's Material3 action recipe; this mapping owns M3 roles only.
SK.StyleVariation {
    id: root
    required property Material3Style sourceStyle
    property Material3Theme tokens: sourceStyle.tokens
    required property color containerColor
    required property color contentColor
    property color checkedContainerColor: tokens.primary
    property color checkedContentColor: tokens.primaryForeground
    property bool outlined: false
    property bool elevated: false
    property bool hoverElevation: false
    property color disabledFill: tokens.disabledButtonContainer
    property bool transparentContainer: containerColor.a === 0

    control {
        text.color: root.contentColor
        background {
            color: root.containerColor
            border.width: root.outlined ? root.tokens.outlineWidth : 0
            border.color: root.tokens.outline
            shadow.visible: root.elevated
            shadow.delegate: root.hoverElevation ? root.sourceStyle.buttonDelegate.filledShadow
                : root.sourceStyle.buttonDelegate.shadow
        }
        hovered.background.color: root.containerColor
        hovered.background.shadow.visible: root.elevated || root.hoverElevation
        focused.background.color: root.containerColor
        pressed.background.color: root.containerColor
        checked {
            text.color: root.checkedContentColor
            background.color: root.checkedContainerColor
            background.border.width: 0
            hovered.background.color: root.checkedContainerColor
            focused.background.color: root.checkedContainerColor
            pressed.background.color: root.checkedContainerColor
        }
        disabled {
            text.color: root.tokens.disabledLabel
            background {
                color: root.transparentContainer ? root.tokens.transparent
                    : root.disabledFill
                border.color: root.tokens.disabledContainer
                shadow.visible: false
            }
            checked {
                text.color: root.tokens.disabledLabel
                background.color: root.disabledFill
                background.shadow.visible: false
            }
        }
    }
}
