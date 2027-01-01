# Changelog

## Unreleased

- Use a single 10% pressed state and finish quick taps before fading. Match the
  AndroidX common ripple timings on Metal and software, including static reduced motion.
- Correct XS icon sizes, Switch feedback, CheckBox press colors, disabled button
  fills and the native navigation icon color binding.

- Complete the 15 baseline typography roles and fixed/dim color roles.
- Add native focused search, flexible top app bars, range-date selection, opt-in touch density and expressive button/connected input recipes, plus ScrollField and Scroll time mode.
- Style native separators and add an opt-in square docked toolbar variant.
- Match outlined Card border roles in idle, focused and disabled states.
- Preserve fractional Slider and RangeSlider value labels in the control locale.

- Leave no rows behind when a ComboBox is destroyed. They waited for `deleteLater`, and
  StyleKit crashed on them when the application started another QML engine before that.

- Paint icons whose `icon.color` is not set in the control's text color with Qt 6.12.1,
  which no longer writes that color into `icon.color`. A packaged icon with a transparent
  color now takes the text color too; a native icon still keeps the picture's own colors.
- Give `fabSmall` Material 3's medium corner, 12 px instead of 4 px.

- Add the button variations `ghostNeutral` for a quiet action, and `ghostError` and
  `filledError` for actions that destroy work. They use the existing Theme roles.

- Add the `floatingToolBar` tool bar variation (own tone, extra large corners, shadow)
  and `square`, a square shape for buttons of any size.

- Require Qavsi Icons 0.2. Applications now package Material fonts with
  `qavsi_icons_add_material_fonts`; the comparison uses `ALL VARIABLE` to retain
  checked-icon FILL animation. Document source and installed consumer migration.

- Preserve segmented-button selection fill during hover, keyboard focus and press
  across all sizes, Themes and renderers.

- Fix connected icon centering by sharing corner-state geometry with its surface;
  constrain action panels and Button groups to the QCM reference layout.
- Align compact SpinBox arrow/value geometry and BottomSheet handle, padding and
  entry/exit motion with QCM; keep separate modal/standard sheet examples.

- Add QCM-referenced native StyleKit SpinBox and outlined/filled TextArea mappings,
  plus a themed native Drawer-based Material3BottomSheet with modal/standard
  behavior, scrolling, motion policy and software elevation fallback.
- Share SpinBox paint with ColorPicker channels and TextArea floating-label paint
  with TextField, preserving native input and caller values. Map default Label ink
  to the selected Theme for readable sheet headings.

- Port QCM's analog time dial, 12/24-hour selection and Clock/Input modes to an
  embeddable StyleKit TimePicker with caller-owned values, native text editors
  and Theme/reduced-motion/software behavior.
- Move the previous TimePicker Dialog API to `Material3TimePickerDialog`, which
  hosts the same editor and isolates draft edits. Existing Dialog callers must
  rename their type; canonical `acceptedTime` and native Dialog behavior remain.

- Keep time-picker text selection visible, native Escape dismissal intact,
  accessible adjustment guarded, mirrored AM/PM order correct and clock-label
  delegates stable while the value changes.
- Align the application-navigation header with both rail widths and honor
  StyleKit text alignment in button content. Use consistent 24px checked-to-filled
  icons in collapsed and expanded destinations.

- Fix application-navigation Drawer and Details bounds by using the native host
  window overlay. Demonstrate all three responsive modes in a retained resizable
  preview window, preserving search, selection, Theme and motion policy.

- Fix Brightness stalls by scoping every Theme-local variation to its own token
  object instead of retargeting both outgoing and incoming recipe trees.
- Add QCM morphing BusyIndicator geometry/motion and opt-in show/min-hide timing
  through `Material3BusyIndicatorContent`, preserving native running/visible,
  Theme/reduced-motion and software rendering.

- Show semantic primary/secondary/tertiary colors and their raw Tone 50 samples
  with live hex values in Appearance, retaining Content/Fidelity differences in
  both light and dark themes.
- Add MaterialColorScheme.schemeTone for direct MCU palette sampling, sharing
  the cached scheme with semantic roles and preserving the existing color API.

- Add QCM-referenced Idle/Busy/Progress presentation to Material3ButtonContent,
  including icon-only buttons, preserved intrinsic width, transparent indicator
  track and Theme/reduced-motion/software behavior.

- Add QCM spring corners and native group width feedback, retaining selection,
  RTL, caller sizing, reduced motion and software fallback.
- Animate Material FILL in quarter steps through the Material icon provider.
- Add elevated, avatar/editor and application-owned drag feedback to native chips.

- Keep only the Appearance entry in the comparison header; theme selection stays
  in its drawer. Remove the debug motion toggle while retaining the reduced-motion
  API, OS accessibility preference and existing coverage.

- Add all nine Material Color Utilities schemes and 11 missing semantic color
  roles, preserving existing enum values, static defaults and caller bindings.
- Add QCM-referenced palette/seed and brightness choices in a persistent native
  appearance drawer; share Material3Drawer materials and motion with application
  navigation. Color swatches use the native RadioButton colorChoice variation.
- Expand independent QCM color evidence to 54 scenarios and retain source,
  installed, reduced-motion and software consumer coverage.

- Fix Carousel item-model destruction and runtime layout selection, inactive
  ProgressBar rendering, calendar Tab recovery after bound changes, and date
  popup editability when its field becomes read-only/disabled/hidden.
- Use a neutral internal Material3ControlTheme composition root, family-specific
  TextField variations and one picker-private date utility; remove unused QCM
  focus/geometry compatibility state. Generate Carousel/Picker/ScrollBar optical
  recipes from canonical tokens while retaining Theme-owned visual policy.

- Port QCM's six Carousel layouts, native navigation/page indicators, image cards
  and snapping into the independent StyleKit kit, including software and reduced motion.


- Port QCM measured progress paths, determinate/indeterminate waves, Contiguous
  and Retreat motion and play/stop finishing to native StyleKit delegates;
  match the percentage-slider gallery while preserving Theme/software rendering.

- Match QCM date selection visibility and Date/Start date/End date floating labels with locale format hints and editor focus.

- Port QCM's date header and inline year/month selector to native StyleKit buttons;
  calendar navigation preserves selection and keyboard arrows move focus.

- Port the full QCM color-dialog hue wheel/SV triangle and channel steppers,
  with the reference layout, scrim and reduced-motion-aware popup transitions.

- Match QCM's split color swatch launcher and date-input calendar action; remove
  extra date/color dialog launch buttons from the reference gallery.

- Separate embeddable date/color pickers from Dialog hosts; add single/range date
  input and HSV/RGB/alpha channels. Dialog callers migrate to the `Dialog` suffix.
- Style native ScrollBar as a QCM overlay with narrow idle/expanded hover thumb,
  Theme-owned ink and reduced-motion-aware fade.

- Add QCM-referenced linear/circular ProgressBar and circular BusyIndicator on native StyleKit controls, Theme motion, visible reduced-motion feedback and software rendering. Opt-in `Material3ProgressContent` supports live indeterminate mode changes around the Qt 6.12.0 deferred-content defect.

- Add QCM dot, count, capped-count and text badges on one native `SK.Label`, with semantic/contrast roles, full-count accessibility, safe zero handling and Theme/software rendering.

- Add Theme-owned native toolbar/search material and Material3AppNavigation:
  responsive rail/drawer, controlled selection, live native search and modeless details.

- Native ItemDelegate ListItem recipes (one/two/three lines, selected and disabled),
  optional rich list content and filled/elevated/outlined native Card variations;
  source/installed comparison gallery and public behavior checks.

- Add QCM CheckBox styling on native `SK.CheckBox`: unchecked, checked and indeterminate paths, native tristate input, mixed accessibility state, Theme/ripple/focus and software rendering.

- TextField accessible descriptions preserve caller ownership when native placeholder descriptions are active; comparison checks enable accessibility before loading QML.
- Add native navigation bar, rail-item and primary-tab recipes with package icons, Theme motion and software rendering.
- Add QCM Switch track/thumb/icon styling while retaining native checked state, keyboard input and disabled behavior.
- Add horizontal/vertical Slider and RangeSlider recipes, value labels, stops and read-only input policy; protect cancellation when application callbacks destroy a control.
- Add native RadioButton styling and read-only selection/accessibility policy, retaining exclusive groups and application updates.
- Add Assist, Filter, Input, Suggestion and Embed chip recipes on native buttons, with shared disabled selection and a separate trailing Action.
- Connect reference menus to shared native Actions and packaged icons; correct dark-theme content and remove inherited Text Button hover borders while preserving keyboard focus.

- Native `SK.MenuItem`, butonlarla ortak private ripple katmanına bağlandı:
  Metal shader/software painter, menüye özel %10 press ve per-corner mask.
  Native `SK.Menu` için Theme tabanlı 300/150 ms enter/exit yardımcıları eklendi;
  reduced motion, caller transition binding'leri ve native input sahipliği korunur.

- Ripple now follows QCM's Skia wave/sparkle mathematics on Metal and its
 450ms hold-at40% /350ms release /150+150ms fade sequence. The software painter
 keeps a soft-wave fallback; reduced motion uses static pressed feedback.
 Native button activation, theme bindings and cancellation guards remain owned
 by the existing StyleKit delegate; upstream attribution is installed.

- Material3ButtonContent bağımsız Qavsi.Icons Core'a bağlandı; uygulama seçtiğinde
  Material sağlayıcısı gerçek variable-font glyph çizer. Galerinin FILL için
  SVG seçme koşulları kaldırıldı; ikon ailelerinde checked→filled stil verisine
  taşındı, common/FAB istisnaları ve native QIcon yolu korundu.
- İkon görünümü400/24/GRAD0/CurveRendering olarak Theme'den aktarılır; software
  QtRendering fallback'i, transparent renk ve dikdörtgen slot desteği korunur.

- Material3Theme'e opt-in seed/scheme/contrast tabanlı Material Color Utilities
  eklendi. Mevcut statik palette, rol override'ları, StyleKit, tema ve fallback
  korunur; MCU private source implementation olarak Theme'e gömülür.
- QCM karşılaştırması light/dark'ta aynı #bee7fd / Neutral / contrast0 girdisini
  kullanır. Gerçek MdColorMgr'den12 senaryo referansı ve odaklı renk sözleşme
  testleri eklendi; SDK veya Merce/Runtime bağımlılığı eklenmedi.

- Qt 6.12.0 dinamik reader font başlangıç sınırı variation cache hatasından
  ayrı belgelendi. Yalnız test fixture hazırlığındaki native state geçişiyle
  gerçek Theme font assert'i korunur; SDK veya public tüketici API'si değiştirilmez.
- Karşılaştırma QmlMaterial kaynak kapsamına indirildi: Common XS/S/M, Icon
  XS/S/M/L ve üç S width modu. Kitin beş boyut API'si test-only C++/QML
  fixture'larında korunur; demo'ya ek gizli kontroller eklenmez.
- Standalone icon geometry native StyleKit margins/inset eşlemesine taşındı:
  plate 30/40/56/96/136, target 40/48/64/104/144; XS minimum 40 uyarlaması, diğer
  boyutlarda inset 4/padding 8. Caller width/height binding'leri korunur.
- Icon toggle renkleri ve Outlined checked border 1 kaynakla eşlendi; M checked/
  pressed radius 16/12 oldu. ComparisonMetrics yalnız tüketiciye ait appearance 36
  ve common-size 12 sıra aralığını ayırır; With Badges ayrı aktarım ailesidir.

- Boş font ailesi uygulamanın gerçek fontuna çözülür; buton ölçüsü font alias fallback’ine bırakılmaz.

- Common buton geometrisi pinned QmlMaterial'a göre kalibre edildi: Small yatay
  padding 24, XS–XL padding 16/24/24/32/32 ve gap 8/8/8/12/12; Google M3 renkleri,
  Label Large, dikey padding 10 ve caller binding sahipliği korundu.
- FAB köşeleri Small/Normal/Large 4/16/28 ve Extended 16 oldu. Extended mantıksal
  leading/trailing inset'leri ve RTL optik hizası; Create'de aynı native button
  üzerinde display ile 56 px ikon hedefine daralma/genişleme eklendi.
- Karşılaştırmaya iki/altı eylemli inline FAB menüler eklendi: native trigger,
  clipped scrolling viewport, seçim/Escape ile focus dönüşü, klavye dolaşımı ve
  Theme/reduced-motion uyumlu 400/200/100 ms hareket. Genel Menu skin aktarılmaz;
  Qt 6.12 font sınırı nedeniyle action titleMedium tüketicide Theme'e bağlanır.

- Merce’de geliştirilen common/icon/connected/segmented/split/FAB buton tarifleri,
  bağımsız Material3 Theme/variation/delegate katmanına aktarıldı. Native SK.Button
  korunur; özel içerik için opt-in Material3ButtonContent sağlanır.
- Önceki QmlMaterial Actions karşılaştırma galerisi bağımsız source/installed
  tüketici olarak aktarıldı; Google SVG provenance ve eski aile envanteri korundu.
- Kanonik Material3 geometri JSON’u ve bağımsız isteğe bağlı recipe üretici/
  validation araçları taşındı; Node build/runtime gereksinimi olmadı.

- Bağımsız `Qavsi/material3` deposu, MIT lisansı ve kaynak/installed paketinde
  lisans bildirimleri; runtime, Theme ve kontrol API'leri korunur.

- Qt 6.12 StyleKit üzerinde bağımsız Material3 Small Filled button, typed
  light/dark Theme, source/installed CMake tüketimi ve software renderer desteği.
- Sol ekran yerleşimli QML Preview örneği ve native input/caller binding kontrolleri.
- Native `SK.Button` üzerinde pointer/klavye ripple'ı, yalnız klavye focus'unda dış
  halka ve sistem tercihiyle birleşen `Material3Style.reducedMotion` girdisi.
- Tarifin köşelerine kırpılan internal software painter, alpha birikimi olmadan
  hover/focus'a sönme ve cancel/disable/hide temizliği. 300/180 ms ripple süreleri
  ve 2 px halka/2 px boşluk açık Qt uyarlamalarıdır.
- Örnekte manuel hareket seçimi; ripple, klavye focus'u, azaltılmış hareket ve
  source/installed internal delegate aktarımı için contract check kapsamı.
- Metal'de build-time `.qsb` ripple shader'ı; software/diğer backend'lerde painter
  fallback'i ve ortak native Qt focus halkası. Tema, hareket ve input mantığı
  renderer'dan bağımsız; ShaderTools yalnız source build gereksinimi.

- Add native StyleKit date/time/color picker compositions, uncontained ListView
  carousel and direct Qt file-selection example; preserve caller selection bindings.

### Dialog and feedback

- Map native StyleKit Dialog surfaces and button-box spacing; offer explicit
  headline, flat-button footer, modal scrim and reduced-motion transition delegates.
- Add local native ToolTip plain/rich recipes and a native Popup snackbar with
  Action, Close, accessible announcement and visible-only timeout.
