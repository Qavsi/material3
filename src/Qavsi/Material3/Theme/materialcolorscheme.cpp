// Copyright (c) 2026 Enes Alp
// SPDX-License-Identifier: MIT
#include "materialcolorscheme.h"

#include "cpp/scheme/scheme_rainbow.h"
#include "cpp/scheme/scheme_monochrome.h"
#include "cpp/scheme/scheme_vibrant.h"
#include "cpp/scheme/scheme_content.h"
#include "cpp/scheme/scheme_fidelity.h"
#include "cpp/scheme/scheme_expressive.h"
#include "cpp/scheme/scheme_fruit_salad.h"
#include "cpp/scheme/scheme_neutral.h"
#include "cpp/palettes/tones.h"
#include "cpp/scheme/scheme_tonal_spot.h"
#include <QDebug>
#include <algorithm>
#include <cmath>

struct MaterialColorScheme::GeneratedScheme
{
    material_color_utilities::DynamicScheme value;
};

MaterialColorScheme::MaterialColorScheme(QObject *parent) : QObject(parent) {}
MaterialColorScheme::~MaterialColorScheme() = default;

void MaterialColorScheme::setSeedColor(QColor value)
{
    if (!value.isValid()) {
        qWarning("MaterialColorScheme: invalid seed color ignored");
        return;
    }
    value.setAlpha(255);
    if (value == m_seedColor)
        return;
    m_seedColor = value;
    m_generated.reset();
    m_colors.clear();
    emit seedColorChanged();
    emit colorsChanged();
}

void MaterialColorScheme::setDark(bool value)
{
    if (value == m_dark)
        return;
    m_dark = value;
    m_generated.reset();
    m_colors.clear();
    emit darkChanged();
    emit colorsChanged();
}

void MaterialColorScheme::setScheme(Scheme value)
{
    if (value < Neutral || value > FruitSalad) {
        qWarning("MaterialColorScheme: unsupported scheme ignored");
        return;
    }
    if (value == m_scheme)
        return;
    m_scheme = value;
    m_generated.reset();
    m_colors.clear();
    emit schemeChanged();
    emit colorsChanged();
}

void MaterialColorScheme::setContrastLevel(double value)
{
    if (!std::isfinite(value)) {
        qWarning("MaterialColorScheme: non-finite contrast level ignored");
        return;
    }
    value = std::clamp(value, -1.0, 1.0);
    if (value == m_contrastLevel)
        return;
    m_contrastLevel = value;
    m_generated.reset();
    m_colors.clear();
    emit contrastLevelChanged();
    emit colorsChanged();
}

const MaterialColorScheme::GeneratedScheme &MaterialColorScheme::generatedScheme() const
{
    if (!m_generated) {
        namespace mcu = material_color_utilities;
        const mcu::Hct seed(m_seedColor.rgb());
        const auto generated = [&]() -> mcu::DynamicScheme {
            switch (m_scheme) {
            case Neutral: return mcu::SchemeNeutral(seed, m_dark, m_contrastLevel);
            case TonalSpot: return mcu::SchemeTonalSpot(seed, m_dark, m_contrastLevel);
            case Rainbow: return mcu::SchemeRainbow(seed, m_dark, m_contrastLevel);
            case Monochrome: return mcu::SchemeMonochrome(seed, m_dark, m_contrastLevel);
            case Vibrant: return mcu::SchemeVibrant(seed, m_dark, m_contrastLevel);
            case Content: return mcu::SchemeContent(seed, m_dark, m_contrastLevel);
            case Fidelity: return mcu::SchemeFidelity(seed, m_dark, m_contrastLevel);
            case Expressive: return mcu::SchemeExpressive(seed, m_dark, m_contrastLevel);
            case FruitSalad: return mcu::SchemeFruitSalad(seed, m_dark, m_contrastLevel);
            }
            Q_UNREACHABLE_RETURN(mcu::SchemeTonalSpot(seed, m_dark, m_contrastLevel));
        }();
        m_generated = std::make_unique<GeneratedScheme>(GeneratedScheme{generated});
    }
    return *m_generated;
}

QVariantMap MaterialColorScheme::colors() const
{
    if (!m_colors.isEmpty())
        return m_colors;
    const auto &generated = generatedScheme().value;
    m_colors = {
        { QStringLiteral("primaryFixed"), QColor::fromRgba(generated.GetPrimaryFixed()) },
        { QStringLiteral("primaryFixedDim"), QColor::fromRgba(generated.GetPrimaryFixedDim()) },
        { QStringLiteral("primaryFixedForeground"), QColor::fromRgba(generated.GetOnPrimaryFixed()) },
        { QStringLiteral("primaryFixedVariantForeground"), QColor::fromRgba(generated.GetOnPrimaryFixedVariant()) },
        { QStringLiteral("secondaryFixed"), QColor::fromRgba(generated.GetSecondaryFixed()) },
        { QStringLiteral("secondaryFixedDim"), QColor::fromRgba(generated.GetSecondaryFixedDim()) },
        { QStringLiteral("secondaryFixedForeground"), QColor::fromRgba(generated.GetOnSecondaryFixed()) },
        { QStringLiteral("secondaryFixedVariantForeground"), QColor::fromRgba(generated.GetOnSecondaryFixedVariant()) },
        { QStringLiteral("tertiaryFixed"), QColor::fromRgba(generated.GetTertiaryFixed()) },
        { QStringLiteral("tertiaryFixedDim"), QColor::fromRgba(generated.GetTertiaryFixedDim()) },
        { QStringLiteral("tertiaryFixedForeground"), QColor::fromRgba(generated.GetOnTertiaryFixed()) },
        { QStringLiteral("tertiaryFixedVariantForeground"), QColor::fromRgba(generated.GetOnTertiaryFixedVariant()) },
        { QStringLiteral("tertiary"), QColor::fromRgba(generated.GetTertiary()) },
        { QStringLiteral("tertiaryForeground"), QColor::fromRgba(generated.GetOnTertiary()) },
        { QStringLiteral("tertiaryContainer"), QColor::fromRgba(generated.GetTertiaryContainer()) },
        { QStringLiteral("tertiaryContainerForeground"), QColor::fromRgba(generated.GetOnTertiaryContainer()) },
        { QStringLiteral("errorContainer"), QColor::fromRgba(generated.GetErrorContainer()) },
        { QStringLiteral("errorContainerForeground"), QColor::fromRgba(generated.GetOnErrorContainer()) },
        { QStringLiteral("surfaceDim"), QColor::fromRgba(generated.GetSurfaceDim()) },
        { QStringLiteral("surfaceBright"), QColor::fromRgba(generated.GetSurfaceBright()) },
        { QStringLiteral("surfaceContainerLowest"), QColor::fromRgba(generated.GetSurfaceContainerLowest()) },
        { QStringLiteral("inversePrimary"), QColor::fromRgba(generated.GetInversePrimary()) },
        { QStringLiteral("scrim"), QColor::fromRgba(generated.GetScrim()) },
        { QStringLiteral("primary"), QColor::fromRgba(generated.GetPrimary()) },
        { QStringLiteral("error"), QColor::fromRgba(generated.GetError()) },
        { QStringLiteral("errorForeground"), QColor::fromRgba(generated.GetOnError()) },
        { QStringLiteral("primaryForeground"), QColor::fromRgba(generated.GetOnPrimary()) },
        { QStringLiteral("primaryContainer"), QColor::fromRgba(generated.GetPrimaryContainer()) },
        { QStringLiteral("primaryContainerForeground"), QColor::fromRgba(generated.GetOnPrimaryContainer()) },
        { QStringLiteral("secondary"), QColor::fromRgba(generated.GetSecondary()) },
        { QStringLiteral("secondaryForeground"), QColor::fromRgba(generated.GetOnSecondary()) },
        { QStringLiteral("secondaryContainer"), QColor::fromRgba(generated.GetSecondaryContainer()) },
        { QStringLiteral("secondaryContainerForeground"), QColor::fromRgba(generated.GetOnSecondaryContainer()) },
        { QStringLiteral("surface"), QColor::fromRgba(generated.GetSurface()) },
        { QStringLiteral("surfaceForeground"), QColor::fromRgba(generated.GetOnSurface()) },
        { QStringLiteral("surfaceVariant"), QColor::fromRgba(generated.GetSurfaceVariant()) },
        { QStringLiteral("surfaceVariantForeground"), QColor::fromRgba(generated.GetOnSurfaceVariant()) },
        { QStringLiteral("surfaceContainer"), QColor::fromRgba(generated.GetSurfaceContainer()) },
        { QStringLiteral("surfaceContainerLow"), QColor::fromRgba(generated.GetSurfaceContainerLow()) },
        { QStringLiteral("surfaceContainerHigh"), QColor::fromRgba(generated.GetSurfaceContainerHigh()) },
        { QStringLiteral("surfaceContainerHighest"), QColor::fromRgba(generated.GetSurfaceContainerHighest()) },
        { QStringLiteral("inverseSurface"), QColor::fromRgba(generated.GetInverseSurface()) },
        { QStringLiteral("inverseSurfaceForeground"), QColor::fromRgba(generated.GetInverseOnSurface()) },
        { QStringLiteral("outline"), QColor::fromRgba(generated.GetOutline()) },
        { QStringLiteral("outlineVariant"), QColor::fromRgba(generated.GetOutlineVariant()) },
        { QStringLiteral("shadow"), QColor::fromRgba(generated.GetShadow()) }
    };
    return m_colors;
}

QColor MaterialColorScheme::schemeTone(Palette palette, double tone) const
{
    if (!std::isfinite(tone) || palette < PrimaryPalette || palette > TertiaryPalette)
        return {};
    const auto &generated = generatedScheme().value;
    const double boundedTone = std::clamp(tone, 0.0, 100.0);
    switch (palette) {
    case PrimaryPalette: return QColor::fromRgba(generated.primary_palette.get(boundedTone));
    case SecondaryPalette: return QColor::fromRgba(generated.secondary_palette.get(boundedTone));
    case TertiaryPalette: return QColor::fromRgba(generated.tertiary_palette.get(boundedTone));
    }
    Q_UNREACHABLE_RETURN(QColor());
}

QColor MaterialColorScheme::paletteTone(QColor color, double tone) const
{
    if (!color.isValid() || !std::isfinite(tone))
        return {};
    const material_color_utilities::Hct hct(color.rgb());
    const material_color_utilities::TonalPalette palette(hct);
    return QColor::fromRgba(palette.get(std::clamp(tone, 0.0, 100.0)));
}

double MaterialColorScheme::toneOf(QColor color) const
{
    return color.isValid() ? material_color_utilities::Hct(color.rgb()).get_tone() : 0.0;
}
