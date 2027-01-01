pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Theme
import "Material3ButtonRecipe.js" as ButtonRecipe
import "Material3IconButtonRecipe.js" as IconRecipe

// Legacy action names remain stable; app state and native input stay on SK.Button.
QtObject {
    id: root
    required property Material3Style sourceStyle
    required property Material3Theme tokens
    // M3 Expressive Button tokens v41.1.19; keep existing desktop recipes unchanged.
    component ExpressiveSize: ButtonSizeVariation {
        required property real squareRadius
        property bool squareShape: false
        cornerRadius: squareShape ? squareRadius : paintHeight / 2
        useLabelFont: true
        control.checked.background.radius: squareShape ? paintHeight / 2 : squareRadius
        control.checked.pressed.background.radius: pressedRadius
    }
    // M3 Expressive toolbars use a full capsule at the actual allocated size,
    // including a ColumnLayout when the application chooses vertical placement.
    component FloatingToolBar: SK.StyleVariation {
        id: floatingVariation
        required property color containerColor
        toolBar {
            spacing: root.tokens.spacingUnit
            background {
                color: floatingVariation.containerColor
                // Qt Rectangle and our shadow clamp radius to half the short edge.
                // Keep the native delegate; replacing it during StyleKit's reader
                // initialization can crash Qt 6.12.
                radius: Number.MAX_SAFE_INTEGER
                data: Material3MenuParameters {
                    tokens: root.tokens
                    reducedMotion: root.sourceStyle.effectiveReducedMotion
                    elevation: tokens.elevationLevel3
                }
                shadow {
                    visible: true
                    color: root.tokens.shadow
                    opacity: root.tokens.elevationContainerOpacity
                    delegate: root.sourceStyle.menuDelegate.shadow
                }
            }
        }
    }
    component DockedToolBar: SK.StyleVariation {
        id: dockedVariation
        required property color containerColor
        toolBar {
            leftPadding: root.tokens.dockedToolbarHorizontalPadding
            rightPadding: root.tokens.dockedToolbarHorizontalPadding
            background {
                height: root.tokens.appToolbarHeight
                radius: 0
                color: dockedVariation.containerColor
                shadow.visible: false
            }
        }
    }
    // A toolbar action uses its own color pairing, not the general-purpose
    // tonal checkable recipe. The selected 40px plate remains round.
    component ToolBarAction: IconButtonVariation {
        control {
            background.margins: Math.max(0, (tokens.minimumTargetSize - IconRecipe.small.containerHeight) / 2)
            checked.background.radius: IconRecipe.small.containerHeight / 2
        }
    }
    default property list<QtObject> registrations: [
        SK.StyleVariation { name: "standardButtonGroup"; toolBar.spacing: root.tokens.spacingSmall },
        FloatingToolBar { name: "floatingToolBar"; containerColor: root.tokens.surfaceContainer },
        FloatingToolBar { name: "floatingToolBarVibrant"; containerColor: root.tokens.primaryContainer },
        DockedToolBar { name: "dockedToolBar"; containerColor: root.tokens.surfaceContainer },
        DockedToolBar { name: "dockedToolBarVibrant"; containerColor: root.tokens.primaryContainer },
        ToolBarAction { name: "toolBarAction"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.surfaceVariantForeground; checkedContainerColor: tokens.secondaryContainer; checkedContentColor: tokens.secondaryContainerForeground },
        ToolBarAction { name: "toolBarActionVibrant"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.primaryContainerForeground; checkedContainerColor: tokens.surfaceContainer; checkedContentColor: tokens.surfaceForeground },
        ToolBarAction { name: "toolBarActionFilled"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.primary; contentColor: tokens.primaryForeground },
        SK.StyleVariation {
            name: "insetDivider"
            menuSeparator.leftPadding: root.tokens.dividerInset
            menuSeparator.rightPadding: root.tokens.dividerInset
            toolSeparator {
                leftPadding: root.tokens.dividerInset
                rightPadding: root.tokens.dividerInset
                vertical {
                    leftPadding: 0
                    rightPadding: 0
                    topPadding: root.tokens.dividerInset
                    bottomPadding: root.tokens.dividerInset
                }
            }
        },
        ButtonVariation { name: "filled"; hoverElevation: true; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.primary; contentColor: tokens.primaryForeground },
        ButtonVariation { name: "elevated"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.surfaceContainerLow; contentColor: tokens.primary; elevated: true },
        ButtonVariation { name: "filledTonal"; hoverElevation: true; disabledFill: tokens.disabledContainer; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.secondaryContainer; contentColor: tokens.secondaryContainerForeground; checkedContainerColor: tokens.secondary; checkedContentColor: tokens.secondaryForeground },
        ButtonVariation { name: "outline"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.primary; outlined: true },
        ButtonVariation { name: "ghost"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.primary },
        // A quiet action beside a filled one.
        ButtonVariation { name: "ghostNeutral"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.surfaceVariantForeground },
        // Actions that destroy work.
        ButtonVariation { name: "ghostError"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.error },
        ButtonVariation { name: "filledError"; hoverElevation: true; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.error; contentColor: tokens.errorForeground },
        ButtonVariation { name: "checkable"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.secondaryContainer; contentColor: tokens.secondaryContainerForeground },
        SK.StyleVariation { name: "iconOnly"; control.padding: 0; control.spacing: 0 },
        ButtonSizeVariation { name: "buttonExtraSmall"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.extraSmallHeight; minimumIconSize: ButtonRecipe.extraSmallIconSize; pressedRadius: tokens.radiusSmall; horizontalPadding: tokens.buttonExtraSmallPadding },
        ButtonSizeVariation { name: "buttonSmall"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.smallHeight; minimumIconSize: ButtonRecipe.smallIconSize; pressedRadius: tokens.radiusSmall; horizontalPadding: tokens.buttonSmallPadding },
        ButtonSizeVariation { name: "buttonMedium"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.mediumHeight; minimumIconSize: ButtonRecipe.mediumIconSize; pressedRadius: tokens.radiusMedium; horizontalPadding: tokens.buttonMediumPadding },
        ButtonSizeVariation { name: "buttonLarge"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.largeHeight; minimumIconSize: ButtonRecipe.largeIconSize; pressedRadius: tokens.radiusLarge; horizontalPadding: tokens.buttonLargePadding; contentSpacing: tokens.buttonLargeSpacing },
        ButtonSizeVariation { name: "buttonExtraLarge"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.extraLargeHeight; minimumIconSize: ButtonRecipe.extraLargeIconSize; pressedRadius: tokens.radiusLarge; horizontalPadding: tokens.buttonExtraLargePadding; contentSpacing: tokens.buttonExtraLargeSpacing },
        ButtonSizeVariation { name: "buttonSmallRectangular"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.smallHeight; minimumIconSize: ButtonRecipe.smallIconSize; pressedRadius: tokens.radiusSmall; cornerRadius: tokens.radiusMedium; horizontalPadding: tokens.buttonSmallPadding },
        ExpressiveSize { name: "buttonExpressiveExtraSmall"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 32; minimumIconSize: 20; horizontalPadding: 12; contentSpacing: 4; squareRadius: tokens.radiusMedium; pressedRadius: tokens.radiusSmall; labelFont: tokens.labelLarge; outlineWidth: 1 },
        ExpressiveSize { name: "buttonExpressiveExtraSmallSquare"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 32; minimumIconSize: 20; horizontalPadding: 12; contentSpacing: 4; squareRadius: tokens.radiusMedium; pressedRadius: tokens.radiusSmall; labelFont: tokens.labelLarge; outlineWidth: 1; squareShape: true },
        ExpressiveSize { name: "buttonExpressiveSmall"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 40; minimumIconSize: 20; horizontalPadding: 16; contentSpacing: 8; squareRadius: tokens.radiusMedium; pressedRadius: tokens.radiusSmall; labelFont: tokens.labelLarge; outlineWidth: 1 },
        ExpressiveSize { name: "buttonExpressiveSmallSquare"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 40; minimumIconSize: 20; horizontalPadding: 16; contentSpacing: 8; squareRadius: tokens.radiusMedium; pressedRadius: tokens.radiusSmall; labelFont: tokens.labelLarge; outlineWidth: 1; squareShape: true },
        ExpressiveSize { name: "buttonExpressiveMedium"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 56; minimumIconSize: 24; horizontalPadding: 24; contentSpacing: 8; squareRadius: tokens.radiusLarge; pressedRadius: tokens.radiusMedium; labelFont: tokens.titleMedium; outlineWidth: 1 },
        ExpressiveSize { name: "buttonExpressiveMediumSquare"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 56; minimumIconSize: 24; horizontalPadding: 24; contentSpacing: 8; squareRadius: tokens.radiusLarge; pressedRadius: tokens.radiusMedium; labelFont: tokens.titleMedium; outlineWidth: 1; squareShape: true },
        ExpressiveSize { name: "buttonExpressiveLarge"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 96; minimumIconSize: 32; horizontalPadding: 48; contentSpacing: 12; squareRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge; labelFont: tokens.headlineSmall; outlineWidth: 2 },
        ExpressiveSize { name: "buttonExpressiveLargeSquare"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 96; minimumIconSize: 32; horizontalPadding: 48; contentSpacing: 12; squareRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge; labelFont: tokens.headlineSmall; outlineWidth: 2; squareShape: true },
        ExpressiveSize { name: "buttonExpressiveExtraLarge"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 136; minimumIconSize: 40; horizontalPadding: 64; contentSpacing: 16; squareRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge; labelFont: tokens.headlineLarge; outlineWidth: 3 },
        ExpressiveSize { name: "buttonExpressiveExtraLargeSquare"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: 136; minimumIconSize: 40; horizontalPadding: 64; contentSpacing: 16; squareRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge; labelFont: tokens.headlineLarge; outlineWidth: 3; squareShape: true },
        ButtonSizeVariation { name: "small"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.smallHeight; minimumIconSize: ButtonRecipe.smallIconSize; pressedRadius: tokens.radiusSmall; horizontalPadding: tokens.buttonSmallPadding },
        ButtonSizeVariation { name: "large"; sourceStyle: root.sourceStyle; tokens: root.tokens; paintHeight: ButtonRecipe.largeHeight; minimumIconSize: ButtonRecipe.largeIconSize; pressedRadius: tokens.radiusLarge; horizontalPadding: tokens.buttonLargePadding; contentSpacing: tokens.buttonLargeSpacing },
        IconButtonVariation { name: "iconStandard"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.surfaceVariantForeground; checkedContainerColor: tokens.transparent; checkedContentColor: tokens.primary },
        IconButtonVariation { name: "iconFilled"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.primary; contentColor: tokens.primaryForeground },
        IconButtonVariation { name: "iconFilledCheckable"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.surfaceContainerHighest; contentColor: tokens.primary },
        IconButtonVariation { name: "iconTonal"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.secondaryContainer; contentColor: tokens.secondaryContainerForeground; checkedContainerColor: tokens.secondaryContainer; checkedContentColor: tokens.secondaryContainerForeground },
        IconButtonVariation { name: "iconTonalCheckable"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.surfaceContainerHighest; contentColor: tokens.surfaceVariantForeground; checkedContainerColor: tokens.secondaryContainer; checkedContentColor: tokens.secondaryContainerForeground },
        IconButtonVariation { name: "iconOutlined"; sourceStyle: root.sourceStyle; tokens: root.tokens; containerColor: tokens.transparent; contentColor: tokens.surfaceVariantForeground; outlined: true; checkedContainerColor: tokens.inverseSurface; checkedContentColor: tokens.inverseSurfaceForeground },
        IconButtonSizeVariation { name: "iconExtraSmall"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.extraSmall; containerWidth: IconRecipe.extraSmall.defaultWidth },
        IconButtonSizeVariation { name: "iconExtraSmallNarrow"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.extraSmall; containerWidth: IconRecipe.extraSmall.narrowWidth },
        IconButtonSizeVariation { name: "iconExtraSmallWide"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.extraSmall; containerWidth: IconRecipe.extraSmall.wideWidth },
        IconButtonSizeVariation { name: "iconSmall"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.small; containerWidth: IconRecipe.small.defaultWidth },
        IconButtonSizeVariation { name: "iconSmallNarrow"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.small; containerWidth: IconRecipe.small.narrowWidth },
        IconButtonSizeVariation { name: "iconSmallWide"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.small; containerWidth: IconRecipe.small.wideWidth },
        IconButtonSizeVariation { name: "iconMedium"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.medium; containerWidth: IconRecipe.medium.defaultWidth; checkedRadius: tokens.radiusLarge; pressedRadius: tokens.radiusMedium },
        IconButtonSizeVariation { name: "iconMediumNarrow"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.medium; containerWidth: IconRecipe.medium.narrowWidth; checkedRadius: tokens.radiusLarge; pressedRadius: tokens.radiusMedium },
        IconButtonSizeVariation { name: "iconMediumWide"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.medium; containerWidth: IconRecipe.medium.wideWidth; checkedRadius: tokens.radiusLarge; pressedRadius: tokens.radiusMedium },
        IconButtonSizeVariation { name: "iconLarge"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.large; containerWidth: IconRecipe.large.defaultWidth; checkedRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge },
        IconButtonSizeVariation { name: "iconLargeNarrow"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.large; containerWidth: IconRecipe.large.narrowWidth; checkedRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge },
        IconButtonSizeVariation { name: "iconLargeWide"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.large; containerWidth: IconRecipe.large.wideWidth; checkedRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge },
        IconButtonSizeVariation { name: "iconExtraLarge"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.extraLarge; containerWidth: IconRecipe.extraLarge.defaultWidth; checkedRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge },
        IconButtonSizeVariation { name: "iconExtraLargeNarrow"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.extraLarge; containerWidth: IconRecipe.extraLarge.narrowWidth; checkedRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge },
        IconButtonSizeVariation { name: "iconExtraLargeWide"; sourceStyle: root.sourceStyle; tokens: root.tokens; metrics: IconRecipe.extraLarge; containerWidth: IconRecipe.extraLarge.wideWidth; checkedRadius: tokens.radiusExtraLarge; pressedRadius: tokens.radiusLarge },
        // Square shape for any button; one corner in every state. List it before the size.
        SK.StyleVariation {
            name: "square"
            control {
                background.radius: root.tokens.radiusSmall
                pressed.background.radius: root.tokens.radiusSmall
                checked.background.radius: root.tokens.radiusSmall
                checked.pressed.background.radius: root.tokens.radiusSmall
            }
        }
    ]
}
