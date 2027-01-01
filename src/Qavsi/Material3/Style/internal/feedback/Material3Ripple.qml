// Adapted from QmlMaterial 229bc3e6 (MIT) and AOSP realistic ripple (Apache-2.0).
// Copyright (C) 2021 The Android Open Source Project.
// Driver constants: Copyright 2023 Google LLC (BSD). See third_party/ripple-reference.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Qavsi.Material3.Theme

Item {
    id: root
    required property T.AbstractButton control
    required property Material3Theme tokens
    required property bool reduceMotion
    required property color rippleColor
    required property vector4d cornerRadii
    required property bool feedbackEnabled
    required property real stateOpacity
    property real cornerRadius: 0
    property real pressOpacity: tokens.rippleOpacity
    property string feedbackObjectName: "material3.small.feedback"
    readonly property bool hasPaintArea: Math.floor(width * Screen.devicePixelRatio) > 0
        && Math.floor(height * Screen.devicePixelRatio) > 0
    readonly property bool rippleRunning: expansion.running || fade.running
    readonly property bool rippleVisible: rippleOpacity > 0 || (feedbackEnabled && control.pressed)
    readonly property string feedbackRenderer: GraphicsInfo.api === GraphicsInfo.Metal && !shaderFailed
        ? "shader" : "painter"
    readonly property int feedbackShaderStatus: shaderFailed ? ShaderEffect.Error
        : feedbackRenderer === "shader" && feedback.status === Loader.Ready
            ? (feedback.item as ShaderEffect)?.status ?? ShaderEffect.Uncompiled : ShaderEffect.Uncompiled
    property bool shaderFailed: false
    property string feedbackShaderLog: ""
    property point rippleOrigin: Qt.point(width / 2, height / 2)
    property real rippleProgress: 0
    readonly property real rippleOpacity: pressOpacity * strength
    property real centerProgress: 0
    readonly property real ripplePhase: centerProgress * tokens.rippleExpansionDuration
        / tokens.rippleNoiseDuration * tokens.rippleNoisePhase
    readonly property point waveCenter: Qt.point(
        Math.max(0, Math.min(width, rippleOrigin.x)) * (1 - centerProgress) + width * centerProgress / 2,
        Math.max(0, Math.min(height, rippleOrigin.y)) * (1 - centerProgress) + height * centerProgress / 2)
    // Cross-fade to the live hover/focus state without stacking two press layers.
    readonly property real stateLayerOpacity: reduceMotion && control.pressed ? pressOpacity
        : stateOpacity * (1 - strength)
    property real strength: 0
    property bool pointerFocus: false
    Accessible.ignored: true

    function resetRipple(): void {
        fadeIn.stop()
        expansion.stop()
        fade.stop()
        strength = 0
        rippleProgress = 0
        centerProgress = 0
    }

    function beginRipple(): void {
        resetRipple()
        if (!feedbackEnabled)
            return
        rippleOrigin = pointer.active
            ? mapFromItem(pointerArea, pointer.point.pressPosition.x, pointer.point.pressPosition.y)
            : Qt.point(width / 2, height / 2)
        pointerFocus = pointer.active
        if (!reduceMotion) {
            fadeIn.start()
            expansion.start()
        }
    }

    function finishRipple(): void {
        if (reduceMotion || !feedbackEnabled) {
            resetRipple()
        } else if (expansion.running) {
            // A quick tap reaches full opacity and finishes expanding before exit.
            fadeIn.stop()
            strength = 1
        } else if (strength > 0) {
            fade.restart()
        }
    }

    onFeedbackEnabledChanged: {
        if (!feedbackEnabled)
            resetRipple()
        else if (control.pressed)
            beginRipple()
    }
    onReduceMotionChanged: {
        if (control.pressed)
            beginRipple()
        else
            resetRipple()
    }
    Component.onCompleted: {
        if (control.pressed)
            beginRipple()
    }

    Item {
        id: pointerArea
        // Visual parent follows input; QObject ownership stays with the delegate.
        parent: root.control
        width: root.control.width
        height: root.control.height
        Accessible.ignored: true
        PointHandler {
            id: pointer
            target: null
            acceptedButtons: Qt.LeftButton
            onActiveChanged: {
                if (active) {
                    root.pointerFocus = true
                    root.rippleOrigin = root.mapFromItem(pointerArea,
                        point.pressPosition.x, point.pressPosition.y)
                }
            }
        }
    }

    Connections {
        target: root.control
        function onPressedChanged(): void {
            if (root.control.pressed)
                root.beginRipple()
            else
                root.finishRipple()
        }
        function onCanceled(): void {
            root.resetRipple()
        }
        function onActiveFocusChanged(): void {
            root.pointerFocus = false
        }
    }

    ParallelAnimation {
        id: expansion
        NumberAnimation {
            target: root
            property: "rippleProgress"
            to: root.tokens.rippleHoldProgress
            duration: root.tokens.rippleExpansionDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1]
        }
        NumberAnimation {
            target: root
            property: "centerProgress"
            to: 1
            duration: root.tokens.rippleExpansionDuration
        }
        onFinished: if (!root.control.pressed) fade.start()
    }
    NumberAnimation {
        id: fadeIn
        target: root
        property: "strength"
        to: 1
        duration: root.tokens.rippleFadeInDuration
    }
    NumberAnimation {
        id: fade
        target: root
        property: "strength"
        to: 0
        duration: root.tokens.rippleReleaseDuration
        onFinished: root.rippleProgress = 0
    }

    Loader {
        id: feedback
        anchors.fill: parent
        active: root.hasPaintArea
        visible: root.feedbackEnabled
        sourceComponent: root.feedbackRenderer === "shader" ? shaderFeedback : painterFeedback
    }

    Component {
        id: shaderFeedback
        ShaderEffect {
            objectName: root.feedbackObjectName
            property size size: Qt.size(width, height)
            property real cornerRadius: root.cornerRadius
            property vector4d cornerRadii: root.cornerRadii
            property point rippleOrigin: root.waveCenter
            property real rippleProgress: root.rippleProgress
            property real rippleOpacity: root.rippleOpacity
            property real stateOpacity: root.stateLayerOpacity
            property real ripplePhase: root.ripplePhase
            property color rippleColor: root.rippleColor
            property color sparkleColor: root.tokens.rippleSparkleColor
            fragmentShader: "qrc:/Qavsi/Material3/Style/shaders/smallbuttonfeedback.frag.qsb"
            onStatusChanged: {
                if (status === ShaderEffect.Error) {
                    root.feedbackShaderLog = log
                    root.shaderFailed = true
                    console.warn("Material3 ripple shader failed; using painter:", log)
                }
            }
            Accessible.ignored: true
        }
    }

    Component {
        id: painterFeedback
        MaterialButtonFeedback {
            objectName: root.feedbackObjectName
            cornerRadius: root.cornerRadius
            cornerRadii: root.cornerRadii
            rippleOrigin: root.waveCenter
            rippleProgress: root.rippleProgress
            rippleOpacity: root.rippleOpacity
            stateOpacity: root.stateLayerOpacity
            ripplePhase: root.ripplePhase
            rippleColor: root.rippleColor
            sparkleColor: root.tokens.rippleSparkleColor
            Accessible.ignored: true
        }
    }

}
