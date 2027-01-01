// Copyright (c) 2026 Enes Alp
// SPDX-License-Identifier: MIT

#include <QColor>
#include <QFile>
#include <QFont>
#include <QGuiApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QList>
#include <QMetaEnum>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QSignalSpy>

#include <limits>
#include <memory>

namespace {
int assertions = 0;
int failures = 0;

void expect(bool value, const QString &message)
{
    ++assertions;
    if (!value) {
        ++failures;
        qCritical().noquote() << "FAIL:" << message;
    }
}

std::unique_ptr<QObject> create(QQmlEngine &engine, const QByteArray &source,
                                const QVariantMap &inputs = {})
{
    QQmlComponent component(&engine);
    component.setData(source, QUrl(QStringLiteral("qrc:/qavsi-material3-tests/Fixture.qml")));
    auto object = std::unique_ptr<QObject>(component.createWithInitialProperties(inputs));
    expect(object != nullptr, component.errorString());
    return object;
}

QColor color(QObject *object, const char *name)
{
    return object->property(name).value<QColor>();
}

QVariantMap palette(QObject *theme, const QJsonObject &roles)
{
    QVariantMap result;
    for (auto role = roles.begin(); role != roles.end(); ++role)
        result.insert(role.key(), color(theme, role.key().toUtf8().constData()));
    return result;
}

QByteArray themeSource()
{
    return "import QtQuick\nimport Qavsi.Material3.Theme\nMaterial3Theme {}";
}

void checkSchemeToneSamples(QQmlEngine &engine)
{
    auto samples = create(engine, R"(
        import QtQuick
        import Qavsi.Material3.Theme
        QtObject {
            id: root
            property MaterialColorScheme source: MaterialColorScheme {
                seedColor: "#bee7fd"
                scheme: MaterialColorScheme.Content
            }
            readonly property var samples: ({
                seedColor: source.seedColor, scheme: source.scheme, dark: source.dark,
                primary: source.schemeTone(MaterialColorScheme.PrimaryPalette, 50),
                secondary: source.schemeTone(MaterialColorScheme.SecondaryPalette, 50),
                tertiary: source.schemeTone(MaterialColorScheme.TertiaryPalette, 50)
            })
            readonly property color primarySample: samples.primary
            readonly property color secondarySample: samples.secondary
            readonly property color tertiarySample: samples.tertiary
            readonly property color semanticTertiary: source.colors.tertiary
        })");
    if (!samples) return;
    auto *source = samples->property("source").value<QObject *>();
    expect(source, QStringLiteral("raw scheme tones are consumed through the public QML source"));
    if (!source) return;
    const auto tones = [&] {
        return QList<QColor>{color(samples.get(), "primarySample"),
            color(samples.get(), "secondarySample"), color(samples.get(), "tertiarySample")};
    };
    const auto contentLight = tones();
    source->setProperty("dark", true);
    const auto contentDark = tones();
    const auto contentSemanticDark = color(samples.get(), "semanticTertiary");
    const auto schemeMeta = source->metaObject()->enumerator(source->metaObject()->indexOfEnumerator("Scheme"));
    source->setProperty("scheme", schemeMeta.keyToValue("Fidelity"));
    const auto fidelityDark = tones();
    const auto fidelitySemanticDark = color(samples.get(), "semanticTertiary");
    source->setProperty("dark", false);
    const auto fidelityLight = tones();
    expect(contentLight == contentDark && fidelityLight == fidelityDark,
           QStringLiteral("raw Tone 50 palette samples remain stable across light and dark themes"));
    expect(contentLight[0] == fidelityLight[0] && contentLight[1] == fidelityLight[1]
               && contentLight[2] != fidelityLight[2] && contentSemanticDark == fidelitySemanticDark,
           QStringLiteral("Content/Fidelity retain distinct raw tertiary tones when their dark semantic fills coincide"));
    bool nearFifty = true;
    for (const auto &values : {contentLight, fidelityLight}) {
        for (const auto &sample : values) {
            double tone = 0;
            nearFifty = QMetaObject::invokeMethod(source, "toneOf", Q_RETURN_ARG(double, tone),
                           Q_ARG(QColor, sample)) && qAbs(tone - 50.0) < 0.2 && nearFifty;
        }
    }
    expect(nearFifty, QStringLiteral("raw Tone 50 samples retain the requested perceptual lightness"));
}
} // namespace

int main(int argc, char **argv)
{
    QGuiApplication application(argc, argv);
    QQmlEngine engine;
    engine.addImportPath(QString::fromUtf8(QAVSI_COLOR_IMPORT_PATH));
    QSignalSpy warnings(&engine, &QQmlEngine::warnings);
    QFile reference(QStringLiteral(":/qavsi-material3-tests/material-color-reference.json"));
    expect(reference.open(QIODevice::ReadOnly), QStringLiteral("independent QCM reference opens"));
    QJsonParseError parseError;
    const auto document = QJsonDocument::fromJson(reference.readAll(), &parseError);
    expect(parseError.error == QJsonParseError::NoError && document.isObject(),
           QStringLiteral("independent QCM reference is valid JSON"));
    const auto evidence = document.object();
    const auto cases = evidence.value(QStringLiteral("cases")).toArray();
    const auto roles = evidence.value(QStringLiteral("currentQavsiRoleMapping")).toObject();
    auto theme = create(engine, themeSource());
    if (!theme || cases.isEmpty() || roles.isEmpty())
        return 2;

    auto *toneSource = theme->property("colorScheme").value<QObject *>();
    QColor lowTone, highTone, invalidTone;
    double whiteTone = 0;
    const QColor purple(0x67, 0x50, 0xa4);
    const bool toneCalls = toneSource
        && QMetaObject::invokeMethod(toneSource, "paletteTone", Q_RETURN_ARG(QColor, lowTone), Q_ARG(QColor, purple), Q_ARG(double, -10.0))
        && QMetaObject::invokeMethod(toneSource, "paletteTone", Q_RETURN_ARG(QColor, highTone), Q_ARG(QColor, purple), Q_ARG(double, 110.0))
        && QMetaObject::invokeMethod(toneSource, "toneOf", Q_RETURN_ARG(double, whiteTone), Q_ARG(QColor, QColor(Qt::white)));
    expect(toneCalls && lowTone == QColor(Qt::black) && highTone == QColor(Qt::white) && qAbs(whiteTone - 100) < 0.001,
           QStringLiteral("public MCU palette tones clamp to black/white endpoints and expose white L-star"));
    const bool invalidCall = toneSource && QMetaObject::invokeMethod(toneSource, "paletteTone", Q_RETURN_ARG(QColor, invalidTone),
        Q_ARG(QColor, purple), Q_ARG(double, std::numeric_limits<double>::quiet_NaN()));
    expect(invalidCall && !invalidTone.isValid(), QStringLiteral("non-finite palette tones return no color"));

    expect(!theme->property("dynamicColors").toBool(), QStringLiteral("legacy palette remains the default"));
    expect(color(theme.get(), "primary") == QColor(QStringLiteral("#6750a4"))
               && color(theme.get(), "surface") == QColor(QStringLiteral("#fef7ff")),
           QStringLiteral("legacy light primary and surface stay unchanged"));
    const auto staticRoles = evidence.value(QStringLiteral("staticMdcPalettes")).toObject();
    const auto checkStatic = [&](const QString &mode) {
        const auto expected = staticRoles.value(mode).toObject();
        expect(expected.size() == 11, QStringLiteral("the static MDC extension contains eleven semantic roles"));
        for (auto role = expected.begin(); role != expected.end(); ++role)
            expect(color(theme.get(), role.key().toUtf8().constData()) == QColor(role.value().toString()),
                   QStringLiteral("MDC static %1 %2").arg(mode, role.key()));
    };
    checkStatic(QStringLiteral("light"));
    theme->setProperty("dark", true);
    checkStatic(QStringLiteral("dark"));
    expect(color(theme.get(), "primary") == QColor(QStringLiteral("#d0bcff"))
               && color(theme.get(), "surface") == QColor(QStringLiteral("#141218")),
           QStringLiteral("legacy dark primary and surface stay unchanged"));
    const auto schemeIndex = toneSource ? toneSource->metaObject()->indexOfEnumerator("Scheme") : -1;
    const auto schemeEnum = schemeIndex >= 0 ? toneSource->metaObject()->enumerator(schemeIndex) : QMetaEnum();
    expect(schemeEnum.isValid() && schemeEnum.keyToValue("Neutral") == 0
               && schemeEnum.keyToValue("TonalSpot") == 1,
           QStringLiteral("existing public Neutral/TonalSpot enum values remain stable"));
    expect(cases.size() == 54 && schemeEnum.keyCount() == 9,
           QStringLiteral("the independent oracle covers all nine public schemes in both modes and three seeds"));
    theme->setProperty("dynamicColors", true);
    for (const auto &entry : cases) {
        const auto test = entry.toObject();
        const auto seed = test.value(QStringLiteral("seed")).toString();
        const auto scheme = test.value(QStringLiteral("scheme")).toString();
        const bool dark = test.value(QStringLiteral("dark")).toBool();
        bool knownScheme = false;
        const int schemeValue = schemeEnum.keyToValue(scheme.toUtf8().constData(), &knownScheme);
        expect(knownScheme, QStringLiteral("oracle scheme %1 maps to its named public QML enum").arg(scheme));
        if (!knownScheme) continue;
        expect(theme->setProperty("seedColor", QColor(seed))
                   && theme->setProperty("scheme", schemeValue)
                   && theme->setProperty("dark", dark)
                   && theme->setProperty("contrastLevel", 0.0),
               QStringLiteral("dynamic inputs update the same Theme instance"));
        const auto expected = test.value(QStringLiteral("roles")).toObject();
        for (auto role = roles.begin(); role != roles.end(); ++role) {
            const auto name = role.key().toUtf8();
            const auto target = QColor(expected.value(role.value().toString()).toString());
            const auto actual = color(theme.get(), name.constData());
            expect(target.isValid() && actual == target,
                   QStringLiteral("QCM exact ARGB %1/%2/%3 %4 expected %5 actual %6")
                       .arg(seed, scheme, dark ? QStringLiteral("Dark") : QStringLiteral("Light"),
                            role.key(), target.name(QColor::HexArgb), actual.name(QColor::HexArgb)));
        }
    }

    const auto dynamicColor = color(theme.get(), "primary");
    theme->setProperty("dynamicColors", false);
    expect(color(theme.get(), "primary") == QColor(QStringLiteral("#d0bcff")),
           QStringLiteral("disabling dynamic colors restores the static dark palette"));
    checkStatic(QStringLiteral("dark"));
    theme->setProperty("dynamicColors", true);
    expect(color(theme.get(), "primary") == dynamicColor,
           QStringLiteral("re-enabling dynamic colors restores the live scheme"));
    const auto savedSeed = color(theme.get(), "seedColor");
    const auto savedScheme = theme->property("scheme").toInt();
    const auto savedPalette = palette(theme.get(), roles);
    theme->setProperty("seedColor", QColor());
    theme->setProperty("scheme", 999);
    theme->setProperty("contrastLevel", std::numeric_limits<double>::quiet_NaN());
    expect(color(theme.get(), "seedColor") == savedSeed
               && theme->property("scheme").toInt() == savedScheme
               && theme->property("contrastLevel").toDouble() == 0.0
               && palette(theme.get(), roles) == savedPalette,
           QStringLiteral("invalid seed, scheme and NaN preserve the last valid palette through Theme aliases"));
    theme->setProperty("contrastLevel", std::numeric_limits<double>::infinity());
    expect(theme->property("contrastLevel").toDouble() == 0.0,
           QStringLiteral("nonfinite contrast is rejected"));
    theme->setProperty("contrastLevel", 3.0);
    const auto highContrast = palette(theme.get(), roles);
    expect(theme->property("contrastLevel").toDouble() == 1.0 && highContrast != savedPalette,
           QStringLiteral("high contrast clamps to one and generates a changed palette"));
    theme->setProperty("contrastLevel", -3.0);
    expect(theme->property("contrastLevel").toDouble() == -1.0
               && palette(theme.get(), roles) != highContrast,
           QStringLiteral("low contrast clamps to minus one and generates a distinct palette"));
    theme->setProperty("contrastLevel", 0.0);
    QColor alphaSeed(QStringLiteral("#6750a4"));
    alphaSeed.setAlpha(32);
    theme->setProperty("seedColor", alphaSeed);
    expect(color(theme.get(), "seedColor") == QColor(QStringLiteral("#6750a4")),
           QStringLiteral("seed alpha is normalized to opaque before generation"));

    auto overrideRoot = create(engine, R"(
        import QtQuick
        import Qavsi.Material3.Theme
        QtObject {
            id: root
            property color requestedPrimary: "#123456"
            property color requestedTertiaryContainer: "#234567"
            property Material3Theme bound: Material3Theme {
                dynamicColors: true
                primary: root.requestedPrimary
                tertiaryContainer: root.requestedTertiaryContainer
            }
            property Material3Theme explicitRole: Material3Theme {
                dynamicColors: true
                primary: "#aabbcc"
                surfaceBright: "#112233"
            }
        })");
    if (!overrideRoot)
        return 2;
    auto *bound = overrideRoot->property("bound").value<QObject *>();
    auto *explicitRole = overrideRoot->property("explicitRole").value<QObject *>();
    expect(bound && explicitRole, QStringLiteral("caller override fixtures exist"));
    if (bound && explicitRole) {
        for (auto *fixture : {bound, explicitRole}) {
            fixture->setProperty("seedColor", QColor(QStringLiteral("#bee7fd")));
            fixture->setProperty("scheme", 0);
            fixture->setProperty("dark", true);
            fixture->setProperty("dynamicColors", false);
            fixture->setProperty("dynamicColors", true);
        }
        expect(color(bound, "primary") == QColor(QStringLiteral("#123456"))
                   && color(explicitRole, "primary") == QColor(QStringLiteral("#aabbcc"))
                   && color(bound, "tertiaryContainer") == QColor(QStringLiteral("#234567"))
                   && color(explicitRole, "surfaceBright") == QColor(QStringLiteral("#112233")),
               QStringLiteral("seed, scheme, mode and dynamic toggle preserve explicit caller color ownership"));
        overrideRoot->setProperty("requestedPrimary", QColor(QStringLiteral("#654321")));
        overrideRoot->setProperty("requestedTertiaryContainer", QColor(QStringLiteral("#765432")));
        expect(color(bound, "primary") == QColor(QStringLiteral("#654321"))
                   && color(bound, "tertiaryContainer") == QColor(QStringLiteral("#765432")),
               QStringLiteral("the caller color binding remains live after dynamic updates"));
    }

    {
        QQmlEngine secondEngine;
        secondEngine.addImportPath(QString::fromUtf8(QAVSI_COLOR_IMPORT_PATH));
        auto isolated = create(secondEngine, themeSource(), {{"dynamicColors", true},
            {"seedColor", QColor(QStringLiteral("#bee7fd"))}, {"scheme", 0}, {"dark", false}});
        if (!isolated)
            return 2;
        const auto isolatedPalette = palette(isolated.get(), roles);
        theme->setProperty("seedColor", QColor(QStringLiteral("#006875")));
        theme->setProperty("dark", false);
        expect(palette(isolated.get(), roles) == isolatedPalette && palette(theme.get(), roles) != isolatedPalette,
               QStringLiteral("separate engines and Theme instances do not share mutable palettes"));
    }
    expect(!palette(theme.get(), roles).isEmpty(), QStringLiteral("destroying another engine leaves the surviving Theme usable"));

    checkSchemeToneSamples(engine);
    // The public type scale must contain all five Material roles in three sizes.
    auto baseline = create(engine, themeSource());
    if (!baseline)
        return 2;
    for (const auto *role : {"rippleOpacity", "navigationRippleOpacity", "menuRippleOpacity", "interactionOpacity"})
        expect(qAbs(baseline->property(role).toDouble() - 0.10) < 0.0001, QString::fromLatin1(role));
    for (const auto *role : {"switchStateLayerDiameter", "checkBoxStateLayerDiameter", "radioStateLayerDiameter"})
        expect(baseline->property(role).toInt() == 40, QString::fromLatin1(role));
    expect(baseline->property("switchThumbPressedDiameter").toInt() == 28,
           QStringLiteral("switch thumb stays inside the state layer"));
    for (const bool dark : {false, true}) {
        baseline->setProperty("dark", dark);
        expect(color(baseline.get(), "checkBoxPressedStateLayer") == color(baseline.get(), "primary")
                   && color(baseline.get(), "checkBoxSelectedPressedStateLayer") == color(baseline.get(), "surfaceForeground"),
               QStringLiteral("CheckBox press uses the next selection's ink"));
    }
    baseline->setProperty("dark", false);
    struct TypeMetric { const char *role; int size; int lineHeight; QFont::Weight weight; double tracking; };
    const TypeMetric scale[] = {
        {"displayLarge", 57, 64, QFont::Normal, -0.25},
        {"displayMedium", 45, 52, QFont::Normal, 0},
        {"displaySmall", 36, 44, QFont::Normal, 0},
        {"headlineLarge", 32, 40, QFont::Normal, 0},
        {"headlineMedium", 28, 36, QFont::Normal, 0},
        {"headlineSmall", 24, 32, QFont::Normal, 0},
        {"titleLarge", 22, 28, QFont::Normal, 0},
        {"titleMedium", 16, 24, QFont::Medium, 0.15},
        {"titleSmall", 14, 20, QFont::Medium, 0.1},
        {"bodyLarge", 16, 24, QFont::Normal, 0.5},
        {"bodyMedium", 14, 20, QFont::Normal, 0.25},
        {"bodySmall", 12, 16, QFont::Normal, 0.4},
        {"labelLarge", 14, 20, QFont::Medium, 0.1},
        {"labelMedium", 12, 16, QFont::Medium, 0.5},
        {"labelSmall", 11, 16, QFont::Medium, 0.5},
    };
    baseline->setProperty("fontFamily", QStringLiteral("Test family"));
    for (const auto &metric : scale) {
        const auto font = baseline->property(metric.role).value<QFont>();
        const auto lineHeightName = QByteArray(metric.role) + "LineHeight";
        expect(font.pixelSize() == metric.size && font.weight() == metric.weight
                   && qAbs(font.letterSpacing() - metric.tracking) < 0.01
                   && font.family() == QStringLiteral("Test family")
                   && baseline->property(lineHeightName.constData()).toInt() == metric.lineHeight,
               QStringLiteral("Material type scale: %1").arg(QString::fromLatin1(metric.role)));
    }
    const QMap<QByteArray, QString> fixedColors{
        {"primaryFixed", "#eaddff"}, {"primaryFixedDim", "#d0bcff"},
        {"primaryFixedForeground", "#21005d"}, {"primaryFixedVariantForeground", "#4f378b"},
        {"secondaryFixed", "#e8def8"}, {"secondaryFixedDim", "#ccc2dc"},
        {"secondaryFixedForeground", "#1d192b"}, {"secondaryFixedVariantForeground", "#4a4458"},
        {"tertiaryFixed", "#ffd8e4"}, {"tertiaryFixedDim", "#efb8c8"},
        {"tertiaryFixedForeground", "#31111d"}, {"tertiaryFixedVariantForeground", "#633b48"},
    };
    for (const bool dark : {false, true}) {
        baseline->setProperty("dark", dark);
        for (auto it = fixedColors.cbegin(); it != fixedColors.cend(); ++it)
            expect(color(baseline.get(), it.key().constData()) == QColor(it.value()),
                   QStringLiteral("fixed static role in both modes: %1").arg(QString::fromLatin1(it.key())));
    }
    baseline->setProperty("dynamicColors", true);
    baseline->setProperty("seedColor", QColor("#006875"));
    baseline->setProperty("dark", false);
    auto *scheme = baseline->property("colorScheme").value<QObject *>();
    const auto lightFixed = scheme->property("colors").toMap();
    baseline->setProperty("dark", true);
    const auto darkFixed = scheme->property("colors").toMap();
    for (auto it = fixedColors.cbegin(); it != fixedColors.cend(); ++it) {
        const auto name = QString::fromLatin1(it.key());
        expect(lightFixed.value(name).value<QColor>().isValid()
                   && darkFixed.value(name).value<QColor>().isValid()
                   && color(baseline.get(), it.key().constData()) == darkFixed.value(name).value<QColor>(),
               QStringLiteral("dynamic fixed role is exposed through Theme: %1").arg(name));
    }
    const auto generated = color(baseline.get(), "primaryFixed");
    baseline->setProperty("seedColor", QColor("#e80a26"));
    expect(generated.isValid() && color(baseline.get(), "primaryFixed").isValid()
               && color(baseline.get(), "primaryFixed") != generated,
           QStringLiteral("fixed roles react to changes in the dynamic seed"));


    expect(warnings.isEmpty(), QStringLiteral("no QML warnings during dynamic color transitions"));
    qInfo() << "Material colors:" << "assertions" << assertions << "failures" << failures;
    return failures ? 1 : 0;
}
