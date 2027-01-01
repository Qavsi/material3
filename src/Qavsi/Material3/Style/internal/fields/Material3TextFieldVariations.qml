pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme

QtObject {
    id: root
    required property Material3Style sourceStyle
    property Material3Theme tokens: sourceStyle.tokens
    readonly property SK.StyleVariation filledTextArea: SK.StyleVariation {
        name: "textAreaFilled"
        textArea {
            topPadding: root.tokens.textFieldFilledTopPadding
            bottomPadding: root.tokens.textFieldFilledBottomPadding
            background {
                color: root.tokens.textFieldFilledContainer
                border.color: root.tokens.textFieldIndicator
                data: Material3TextFieldParameters { tokens: root.tokens; reducedMotion: root.sourceStyle.effectiveReducedMotion; filled: true }
            }
            disabled.background.color: root.tokens.textFieldDisabledFilledContainer
        }
    }
    // Expressive filled tonal fields; inner connected corners use the kit's 4px shape token.
    component ExpressiveFilledField: Material3TextFieldVariation {
        id: field
        property real topRadius: tokens.radiusMedium
        property real bottomRadius: tokens.radiusMedium
        filled: true
        expressive: true
        textField {
            background {
                color: field.tokens.surfaceContainer
                border.color: field.tokens.transparent
                topLeftRadius: field.topRadius
                topRightRadius: field.topRadius
                bottomLeftRadius: field.bottomRadius
                bottomRightRadius: field.bottomRadius
            }
            focused.background.border.color: field.tokens.transparent
            hovered.background.border.color: field.tokens.transparent
            disabled.background.color: Qt.alpha(field.tokens.surfaceContainer, field.tokens.disabledContainerOpacity)
        }
    }
    readonly property ExpressiveFilledField expressiveFilled: ExpressiveFilledField {
        name: "textFieldExpressiveFilled"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: root.tokens.textFieldMedium
    }
    readonly property ExpressiveFilledField connectedFirst: ExpressiveFilledField {
        name: "textFieldConnectedFirst"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: root.tokens.textFieldMedium
        bottomRadius: tokens.radiusExtraSmall
    }
    readonly property ExpressiveFilledField connectedMiddle: ExpressiveFilledField {
        name: "textFieldConnectedMiddle"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: root.tokens.textFieldMedium
        topRadius: tokens.radiusExtraSmall; bottomRadius: tokens.radiusExtraSmall
    }
    readonly property ExpressiveFilledField connectedLast: ExpressiveFilledField {
        name: "textFieldConnectedLast"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: root.tokens.textFieldMedium
        topRadius: tokens.radiusExtraSmall
    }
    readonly property Material3TextFieldVariation filledTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldFilled"
        metrics: root.tokens.textFieldMedium
        filled: true
    }
    readonly property Material3TextFieldVariation outlinedExtraSmallTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldOutlinedExtraSmall"
        metrics: root.tokens.textFieldExtraSmall
        filled: false
    }
    readonly property Material3TextFieldVariation outlinedSmallTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldOutlinedSmall"
        metrics: root.tokens.textFieldSmall
        filled: false
    }
    readonly property Material3TextFieldVariation outlinedMediumTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldOutlinedMedium"
        metrics: root.tokens.textFieldMedium
        filled: false
    }
    readonly property Material3TextFieldVariation outlinedLargeTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldOutlinedLarge"
        metrics: root.tokens.textFieldLarge
        filled: false
    }
    readonly property Material3TextFieldVariation outlinedExtraLargeTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldOutlinedExtraLarge"
        metrics: root.tokens.textFieldExtraLarge
        filled: false
    }
    readonly property Material3TextFieldVariation filledExtraSmallTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldFilledExtraSmall"
        metrics: root.tokens.textFieldExtraSmall
        filled: true
    }
    readonly property Material3TextFieldVariation filledSmallTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldFilledSmall"
        metrics: root.tokens.textFieldSmall
        filled: true
    }
    readonly property Material3TextFieldVariation filledMediumTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldFilledMedium"
        metrics: root.tokens.textFieldMedium
        filled: true
    }
    readonly property Material3TextFieldVariation filledLargeTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldFilledLarge"
        metrics: root.tokens.textFieldLarge
        filled: true
    }
    readonly property Material3TextFieldVariation filledExtraLargeTextField: Material3TextFieldVariation {
        sourceStyle: root.sourceStyle
        tokens: root.tokens
        name: "textFieldFilledExtraLarge"
        metrics: root.tokens.textFieldExtraLarge
        filled: true
    }

}
