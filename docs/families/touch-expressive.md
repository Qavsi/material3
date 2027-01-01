# Optional touch density and Material 3 Expressive controls

`Material3Theme.touchDensity` is `false` by default. Enable it on your light and dark
Theme objects to raise the implicit minimum target for the compact buttons,
icon buttons, checkboxes, radio buttons, switches and chips to 48 logical pixels.
The default desktop 40px button keeps its 40px painted plate; touch mode centers
it inside the larger native control. Explicit application widths/heights can
still override implicit sizes, so this is not an app-wide accessibility guarantee.

Use `buttonExpressiveExtraSmall`, `buttonExpressiveSmall`, `buttonExpressiveMedium`,
`buttonExpressiveLarge` or `buttonExpressiveExtraLarge` on native SK.Button, plus
`Material3ButtonContent { control: button }` for the size-specific typography and
icon minima. Add the `Square` suffix for the alternate corner shape. Legacy
`buttonMedium`, `buttonLarge` and `buttonExtraLarge` geometry is unchanged;
Expressive medium, large and extra large paint heights are 56, 96 and 136px.
`Material3ButtonContent.labelFont` is explicitly overridable. Qt 6.12 StyleKit
cannot assign typography per variation to the stock contentItem, so use the
existing content helper when requesting the Expressive label. The opt-in sizes
use the AndroidX [Button token family](https://android.googlesource.com/platform/frameworks/support.git/+/HEAD/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/ButtonMediumTokens.kt)
version 41.1.19 for height, icon, padding, label role, stroke and corner roles.

Use `textFieldExpressiveFilled` for the rounded tonal field or
`textFieldConnectedFirst`, `textFieldConnectedMiddle`, `textFieldConnectedLast`
for stacked connected groups with independent native text input. The AndroidX
[TextFieldDefaults](https://android.googlesource.com/platform/frameworks/support.git/+/HEAD/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/TextFieldDefaults.kt)
exposes Medium rounded shape and tonal surface container. Connected inner
corners use this kit's 4px shape as an adaptation, not a claimed official
connected-layout token. Baseline filled and outlined variations stay unchanged.

ScrollField and the Scroll mode of TimePicker remain a separate experiment until native pointer/touch and format-switch regressions pass. They are not exported by this verified core slice.
