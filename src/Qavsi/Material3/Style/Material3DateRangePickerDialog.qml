pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.StyleKit as SK

Material3PickerDialog {
    id: root
    property date rangeStart: new Date(NaN)
    property date rangeEnd: new Date(NaN)
    property date minimumDate: new Date(1900, 0, 1)
    property date maximumDate: new Date(2100, 11, 31)
    property date currentStart: new Date(NaN)
    property date currentEnd: new Date(NaN)
    property alias month: picker.month
    property alias year: picker.year
    property alias displayMode: picker.displayMode
    property alias inputDateFormat: picker.inputDateFormat
    readonly property bool selectionValid: picker.pendingRangeValid
    signal acceptedRange(date start, date end)

    title: qsTr("Select date range")
    header: null
    padding: 0
    implicitWidth: root.tokens.pickerWidth
    function selectDate(value: date): void { picker.selectDate(value) }

    onAboutToShow: {
        currentStart = picker.isSelectable(rangeStart) ? rangeStart : new Date(NaN)
        currentEnd = picker.isSelectable(currentStart) && picker.isSelectable(rangeEnd)
            && picker.dayNumber(rangeEnd) >= picker.dayNumber(currentStart) ? rangeEnd : new Date(NaN)
        const today = new Date()
        const first = picker.isSelectable(currentStart) ? currentStart : picker.isSelectable(today) ? today
            : picker.isSelectable(minimumDate) ? minimumDate : picker.isSelectable(maximumDate) ? maximumDate : today
        picker.month = first.getMonth()
        picker.year = first.getFullYear()
        picker.focusedDate = first
        picker.navigation = Material3DatePicker.Days
        picker.displayMode = Material3DatePicker.Calendar
        picker.resetRangeInputs()
    }
    onAccepted: {
        if (selectionValid)
            acceptedRange(picker.pendingRangeStart, picker.pendingRangeEnd)
    }
    contentItem: Material3DatePicker {
        id: picker
        locale: root.locale
        supportingText: root.title
        selectionMode: Material3DatePicker.Range
        rangeStart: root.currentStart
        rangeEnd: root.currentEnd
        minimumDate: root.minimumDate
        maximumDate: root.maximumDate
        onRangeChangeRequested: (start, end) => {
            root.currentStart = start
            root.currentEnd = end
        }
    }
    footer: SK.DialogButtonBox {
        standardButtons: root.standardButtons
        delegate: SK.Button {
            flat: true
            enabled: SK.DialogButtonBox.buttonRole !== SK.DialogButtonBox.AcceptRole || root.selectionValid
        }
    }
}
