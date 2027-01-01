# Baseline Material 3 audit (Qt desktop)

## Scope

The official [components index](https://m3.material.io/components) distinguishes baseline designs from the newer Expressive designs. This kit's public `Qt.labs.StyleKit` controls remain the input, focus, Action and accessibility owners. QML variations adapt appearance. Qt logical pixels are used for dimensions. The existing 40px minimum and QCM compact XS–XL recipes remain the defaults. The opt-in Material3Theme.touchDensity raises the native target size for supported compact controls to 48px without enlarging the visible 40px button plate.

### Native baseline corrections

| Area | Implemented contract | Reference |
| --- | --- | --- |
| Typography | All 15 baseline `font` roles and corresponding `*LineHeight` metrics. DisplayMedium 45/52, DisplaySmall 36/44 and HeadlineLarge 32/40 are additive. | [Material typography](https://m3.material.io/styles/typography/applying-type), [official Compose scale](https://developer.android.com/develop/ui/compose/designsystems/material3#typography) |
| Color | Primary, secondary and tertiary fixed, fixed-dim, on-fixed and on-fixed-variant roles. Static legacy palettes keep these colors unchanged in either mode; dynamic roles use the existing MCU algorithm, including its scheme/contrast rules. | [Material color roles](https://m3.material.io/styles/color/the-color-system) |
| Card | Outlined cards use outlineVariant; disabled uses outline at 12% on surface; interactive focus uses onSurface. | [Material cards](https://m3.material.io/components/cards/specs) |
| Divider | Native `SK.ToolSeparator` and `SK.MenuSeparator` draw a 1px line in `outlineVariant`. `insetDivider` adds 16px on the ends, in either orientation; menu separation adds 8px vertical space. Decorative lines do not take keyboard focus. | [Material divider](https://m3.material.io/components/divider/guidelines), [official divider tokens](https://android.googlesource.com/platform/frameworks/support.git/+/HEAD/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/DividerTokens.kt) |
| Docked toolbar | Opt-in `dockedToolBar` native variation with 64px minimum background height, square corners, surfaceContainer and horizontal padding of 16. Floating variants now use the full capsule, standard or vibrant semantic roles, with separate action and FAB recipes. The unqualified pill and generic icon/FAB variations remain unchanged. | [Material toolbars](https://m3.material.io/components/toolbars/specs), [official docked tokens](https://android.googlesource.com/platform/frameworks/support/+/304a9372a19a2caec35b57e6ffaed05da55422d9/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/DockedToolbarTokens.kt) |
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

## Coverage map and limits

This audit starts from public `ffebb542ad47fc4a793746d8b38e907f9393fb9d`. Names alone do not establish parity; the kit is a Qt desktop implementation with documented opt-in variations and native APIs.

| Official component area | Existing native kit / baseline coverage | Limits |
| --- | --- | --- |
| Buttons, icon buttons, FAB, extended FAB, segmented buttons | Native StyleKit Button variations, ButtonGroup, explicit content helper, busy-button feedback | QCM desktop measurements retained; Enable Material3Theme.touchDensity for 48px implicit hit targets on supported compact controls; default desktop geometry stays unchanged. Explicit app sizes can override implicit targets. The opt-in expressive XS–XL and square recipes add 56/96/136px medium/large/XL plates; Expressive groups, split buttons and FAB menu remain adaptations, not exact Android motion equivalents. |
| Checkboxes, radio buttons, switches | Native controls with selection, keyboard/disabled behavior and visual feedback | Full cross-device accessibility audit remains separate. |
| Chips, badges | Assist/filter/input/suggestion and native Label-based badge recipes | The newer Expressive split/connected/slot treatment is not fully equivalent across platforms. |
| Sliders, progress indicators | Native Slider/RangeSlider, progress/busy visual factories, fractional label correction | No universal product-specific value/units formatter; wavy progress/morphing loading are adapted. |
| Cards, lists, dividers | Filled/elevated/outlined card variants, list delegates, native semantic separators | Native views own list models, interaction and virtualization. Expressive segmented lists may require new recipes. |
| Menus and inputs | Native Menu/MenuItem, ComboBox, text fields and text area, keyboard focus | Native selection/input preserved; opt-in Expressive filled/connected text field variants are available; full Expressive menu and text-field visual-state parity is not claimed. |
| Navigation, tabs, toolbar, search | Responsive rail/drawer and destination recipe, tab variants, floating/pill/docked toolbar, native Material3TopAppBar (small/medium/large flexible/search), Material3SearchView (docked/full-window results). |  Full native adaptive pane behavior depends on the consuming app. |
| Feedback | Modal Dialog, tooltip, Snackbar | Full-screen Android navigation and platform gestures are not a desktop requirement. |
| Date/time and carousel | Single date and date-range picker/dialog, time picker and dialog with opt-in Scroll mode, native scroll field and carousel adapters |  Platform-specific gestures/scroll physics and all picker layouts are not identical to Android. |
| Sheets | Native bottom Drawer with standard/modal behavior; native side sheet | The bottom sheet is compact/mobile-oriented and stays attached to the bottom edge. On desktop, choose side sheet, context menu or dialog instead; no claim of a detached desktop bottom sheet. |

[Material desktop components guidance](https://m3.material.io/foundations/desktop/components) calls for adaptable geometry rather than stretched mobile layouts. The newer Expressive chip/list/menu styles and complete time-picker/scroll-field parity remain separate. Native rounded/connected field variants, touch sizing, ScrollField and Scroll time mode are available as opt-in recipes; the native wheel tests cover a single tap selection signal, swipe with native settling, keyboard and exact/invalid input, and 12/24-hour formats.

## Toolbar appearance and native actions

The [Material 3 toolbar specs](https://m3.material.io/components/toolbars/specs)
and the official [standard](https://github.com/androidx/androidx/blob/androidx-main/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/StandardToolbarTokens.kt),
[vibrant](https://github.com/androidx/androidx/blob/androidx-main/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/VibrantToolbarTokens.kt)
and [FAB](https://github.com/androidx/androidx/blob/androidx-main/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/FloatingToolbarFabTokens.kt)
tokens define the semantic roles. For the standard action, the generated token
and the reference illustration use OnSurfaceVariant, not the older Primary
caption. Qavsi follows the generated token.

| Recipe | Standard | Vibrant |
| --- | --- | --- |
| Floating container | `floatingToolBar`: SurfaceContainer | `floatingToolBarVibrant`: PrimaryContainer |
| Docked container | `dockedToolBar`: SurfaceContainer | `dockedToolBarVibrant`: PrimaryContainer |
| Native icon or toggle | `toolBarAction`: OnSurfaceVariant; selected SecondaryContainer / OnSecondaryContainer | `toolBarActionVibrant`: OnPrimaryContainer; selected SurfaceContainer / OnSurface |
| Emphasized action | `toolBarActionFilled`: Primary / OnPrimary | same |
| Adjacent native 56px FAB | `toolBarFab`: SecondaryContainer / OnSecondaryContainer | `toolBarFabVibrant`: TertiaryContainer / OnTertiaryContainer |

Floating shape is rounded to half its actual shorter dimension; a horizontal
bar has a 64px default minimum height and 4px default item spacing. A vertical bar can use the same variation
with an explicit 64px width and a ColumnLayout. The floating elevation is level
3, adjacent FAB elevation level 1 as defined by the generated Material 3
toolbar FAB tokens. The opt-in `toolBarFabRaised` and
`toolBarFabVibrantRaised` reuse the normal FAB's level 3 elevation for a more
emphasized independent action (as in the toolbar overview hero illustration).
They are a raised Qavsi option, not a replacement for the default toolbar FAB. The docked shape remains flat with 16px
horizontal padding and no elevation. Compact toolbar actions are 40px, with a
48px implicit hit target in touch mode and an unchanged 40px painted area.
Selected toolbar toggles use round plates; pressed states retain the native
Material feedback. Generic icon/FAB styles and previous explicit desktop
sizes remain unchanged. Existing `floatingToolBar` users now get the corrected
surface and capsule without changing application code.

These are opt-in color and shape recipes, not a new toolbar wrapper. The
application supplies native button actions, layout, accessibility labels,
external placement/margins, selection, collapse/overflow, and its theme seed.
Explicitly use the matching child recipe; a parent does not recolor unrelated
controls automatically.

```qml
SK.ToolBar {
    SK.StyleVariation.variations: ["floatingToolBarVibrant"]
    RowLayout {
        anchors.fill: parent
        SK.Button {
            id: bold
            SK.StyleVariation.variations: ["toolBarActionVibrant"]
            icon.name: "material:format_bold"
            display: SK.Button.IconOnly
            Accessible.name: qsTr("Bold")
            checkable: true
            contentItem: Material3ButtonContent { control: bold }
        }
    }
}
```
