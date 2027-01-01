// Adapted from QmlMaterial 229bc3e6 (MIT) and AOSP realistic ripple (Apache-2.0).
// Copyright (C) 2021 The Android Open Source Project.
// Driver constants: Copyright 2023 Google LLC (BSD). See third_party/ripple-reference.
#include "materialbuttonfeedback.h"

#include <QPainter>
#include <QPainterPath>
#include <algorithm>
#include <cmath>

namespace {
qreal unit(qreal value)
{
    return std::isfinite(value) ? std::clamp(value, qreal(0), qreal(1)) : 0;
}
}

MaterialButtonFeedback::MaterialButtonFeedback(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
    setRenderTarget(QQuickPaintedItem::Image);
    setAcceptedMouseButtons(Qt::NoButton);
    connect(this, &MaterialButtonFeedback::appearanceChanged, this, [this] { update(); });
}

void MaterialButtonFeedback::paint(QPainter *painter)
{
    const QRectF container = boundingRect();
    if (container.isEmpty() || !std::isfinite(container.width())
        || !std::isfinite(container.height()) || !m_rippleColor.isValid()
        || m_rippleColor.alphaF() <= 0)
        return;
    const auto radius = [this, &container](float value) {
        const qreal candidate = value >= 0 ? qreal(value) : m_cornerRadius;
        return std::isfinite(candidate)
            ? std::clamp(candidate, qreal(0), std::min(container.width(), container.height()) / 2) : 0;
    };
    const qreal topLeft = radius(m_cornerRadii.x());
    const qreal topRight = radius(m_cornerRadii.y());
    const qreal bottomLeft = radius(m_cornerRadii.z());
    const qreal bottomRight = radius(m_cornerRadii.w());
    const qreal right = container.right();
    const qreal bottom = container.bottom();
    QPainterPath mask;
    mask.moveTo(topLeft, 0);
    mask.lineTo(right - topRight, 0);
    mask.arcTo(right - 2 * topRight, 0, 2 * topRight, 2 * topRight, 90, -90);
    mask.lineTo(right, bottom - bottomRight);
    mask.arcTo(right - 2 * bottomRight, bottom - 2 * bottomRight,
               2 * bottomRight, 2 * bottomRight, 0, -90);
    mask.lineTo(bottomLeft, bottom);
    mask.arcTo(0, bottom - 2 * bottomLeft, 2 * bottomLeft, 2 * bottomLeft, 270, -90);
    mask.lineTo(0, topLeft);
    mask.arcTo(0, 0, 2 * topLeft, 2 * topLeft, 180, -90);
    mask.closeSubpath();

    const qreal baseAlpha = m_rippleColor.alphaF() * unit(m_stateOpacity);
    if (baseAlpha > 0) {
        QColor stateColor = m_rippleColor;
        stateColor.setAlphaF(baseAlpha);
        painter->fillPath(mask, stateColor);
    }

    const qreal progress = unit(m_rippleProgress);
    const qreal waveAlpha = m_rippleColor.alphaF() * unit(m_rippleOpacity);
    if (waveAlpha <= 0 || progress <= 0)
        return;
    const auto position = [](qreal value, qreal extent) {
        return std::isfinite(value) ? std::clamp(value, qreal(0), extent) : extent / 2;
    };
    const QPointF center(position(m_rippleOrigin.x(), container.width()),
                        position(m_rippleOrigin.y(), container.height()));
    const qreal start = std::max(container.width(), container.height()) * 0.3;
    const qreal end = std::hypot(container.width(), container.height()) / 2 + 8;
    const qreal waveRadius = start + (end - start) * progress;
    QColor ink = m_rippleColor;
    ink.setAlphaF(waveAlpha);
    painter->save();
    painter->setClipPath(mask);
    painter->setPen(Qt::NoPen);
    painter->setBrush(ink);
    painter->drawEllipse(center, waveRadius, waveRadius);
    painter->restore();
}
