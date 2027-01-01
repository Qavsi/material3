# Baseline Material 3 audit (Qt desktop)

## Scope

The official [components index](https://m3.material.io/components) distinguishes baseline designs from the newer Expressive designs. This kit's public `Qt.labs.StyleKit` controls remain the input, focus, Action and accessibility owners. QML variations adapt appearance. Qt logical pixels are used for dimensions. The existing 40px minimum and QCM compact XS–XL recipes are desktop adaptations, not a claim of 48dp touch-target compliance; the 48dp touch requirement is separate from visual size.

### Native baseline corrections

| Area | Implemented contract | Reference |
| --- | --- | --- |
| Typography | All 15 baseline `font` roles and corresponding `*LineHeight` metrics. DisplayMedium 45/52, DisplaySmall 36/44 and HeadlineLarge 32/40 are additive. | [Material typography](https://m3.material.io/styles/typography/applying-type), [official Compose scale](https://developer.android.com/develop/ui/compose/designsystems/material3#typography) |
| Color | Primary, secondary and tertiary fixed, fixed-dim, on-fixed and on-fixed-variant roles. Static legacy palettes keep these colors unchanged in either mode; dynamic roles use the existing MCU algorithm, including its scheme/contrast rules. | [Material color roles](https://m3.material.io/styles/color/the-color-system) |
| Card | Outlined cards use outlineVariant; disabled uses outline at 12% on surface; interactive focus uses onSurface. | [Material cards](https://m3.material.io/components/cards/specs) |
| Divider | Native `SK.ToolSeparator` and `SK.MenuSeparator` draw a 1px line in `outlineVariant`. `insetDivider` adds 16px on the ends, in either orientation; menu separation adds 8px vertical space. Decorative lines do not take keyboard focus. | [Material divider](https://m3.material.io/components/divider/guidelines), [official divider tokens](https://android.googlesource.com/platform/frameworks/support.git/+/HEAD/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/DividerTokens.kt) |
| Docked toolbar | Opt-in `dockedToolBar` native variation with 64px minimum background height, square corners, surfaceContainer and horizontal padding of 16. Existing `floatingToolBar` and unqualified pill remain unchanged. | [Material toolbars](https://m3.material.io/components/toolbars/specs), [official docked tokens](https://android.googlesource.com/platform/frameworks/support/+/304a9372a19a2caec35b57e6ffaed05da55422d9/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/DockedToolbarTokens.kt) |
| Slider | Native value-at-position displayed with the control's locale; general notation limits output to 12 significant digits to avoid binary floating-point noise. Bubble grows with text. No change to Slider/RangeSlider values, stepping, preview when live is false, or application ownership. | [Material sliders](https://m3.material.io/components/sliders/overview) |

The existing role names stay compatible: `primaryFixedForeground` means on-primary-fixed and `primaryFixedVariantForeground` means on-primary-fixed-variant (likewise secondary and tertiary).

```qml
SK.ToolBar {
    SK.StyleVariation.variations: ["dockedToolBar"]
    RowLayout {
        anchors.fill: parent
        SK.Button { text: qsTr("Edit"); SK.StyleVariation.variations: ["ghost"] }
        SK.ToolSeparator { orientation: Qt.Vertical; Layout.fillHeight: true }
        SK.Button { text: qsTr("Preview"); SK.StyleVariation.variations: ["ghost"] }
    }
}
SK.ToolSeparator {
    orientation: Qt.Horizontal
    Layout.fillWidth: true
    SK.StyleVariation.variations: ["insetDivider"]
}
Text {
    text: qsTr("A headline")
    font: tokens.headlineLarge
    lineHeightMode: Text.FixedHeight
    lineHeight: tokens.headlineLargeLineHeight
}
```

Native control line boxes and the default application font remain unchanged. The extra typography metrics are available to multiline text explicitly. Application actions, arrangement, selection and model remain application-owned.
