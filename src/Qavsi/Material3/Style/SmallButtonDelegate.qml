import QtQuick

// Qt 6.12 StyleKit creates this component in the control's context.
QtObject {
    readonly property Component shadow: Component {
        SmallButtonShadow { }
    }
    readonly property Component filledShadow: Component {
        SmallButtonShadow { hoverOnly: true }
    }
    readonly property Component background: Component {
        SmallButtonBackground { }
    }
}
