pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Qt.labs.StyleKit as SK
import Qavsi.Material3.Style
import Qavsi.Icons.Material

SK.ApplicationWindow {
    id: root
    width: 820
    height: 720
    visible: true
    SK.StyleKit.style: Material3Style {}
    SK.StyleKit.transitionsEnabled: false
    property int selectedResult: -1
    property string selectedText: ""
    property int edits: 0
    property int submissions: 0
    property int acceptedRanges: 0
    property bool focusDestinationOnResult: false
    property date startDate: new Date(2026, 0, 5)
    property date endDate: new Date(2026, 0, 9)

    function openSearch() { search.open() }
    function openRange() { range.open() }
    function selectDates() { range.selectDate(new Date(2026, 0, 20)); range.selectDate(new Date(2026, 0, 18)) }
    function startInputMode() { range.displayMode = Material3DatePicker.Input }
    function changeTheme() { root.SK.StyleKit.style.themeName = "Dark" }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16
        Material3TopAppBar {
            id: appbar
            objectName: "test.appbar"
            Layout.fillWidth: true
            title: "Project library"
            supportingText: "Recently edited"
            variant: Material3TopAppBar.MediumFlexible
            navigationActions: [SK.Button {
                id: back
                text: "Back"; icon.name: "material:arrow_back"; display: SK.Button.IconOnly
                SK.StyleVariation.variations: ["iconSmall", "iconStandard"]
                contentItem: Material3ButtonContent { control: back }
            }]
        }
        Material3TopAppBar {
            id: bar
            objectName: "test.searchBar"
            Layout.fillWidth: true
            variant: Material3TopAppBar.Search
            searchText: root.selectedText || "Search library"
            onSearchRequested: search.open()
        }
        Material3TopAppBar {
            Layout.fillWidth: true
            variant: Material3TopAppBar.LargeFlexible
            title: "Workspace"
        }
        SK.Button {
            id: openRangeButton
            objectName: "test.openRange"
            text: "Choose date range"; onClicked: range.open()
            contentItem: Material3ButtonContent { control: openRangeButton }
        }
        SK.Label {
            text: root.startDate.toLocaleDateString(Qt.locale()) + " – " + root.endDate.toLocaleDateString(Qt.locale())
        }
        Item { Layout.fillHeight: true }
        SK.TextField {
            id: destination
            objectName: "test.destination"
            Layout.fillWidth: true
            placeholderText: "Opened document"
        }
    }
    Material3SearchView {
        id: search
        objectName: "test.search"
        anchorItem: bar.searchEntry
        results: [
            { text: "Project brief", supportingText: "Documents" },
            { text: "Restricted", enabled: false },
            { text: "Launch roadmap", supportingText: "Plans" }
        ]
        onQueryEdited: root.edits++
        onSearchSubmitted: root.submissions++
        onResultActivated: (index, text) => {
            root.selectedResult = index
            root.selectedText = text
            if (root.focusDestinationOnResult) destination.forceActiveFocus(Qt.OtherFocusReason)
        }
    }
    Material3DateRangePickerDialog {
        id: range
        objectName: "test.range"
        rangeStart: root.startDate
        rangeEnd: root.endDate
        minimumDate: new Date(2026, 0, 1)
        maximumDate: new Date(2026, 11, 31)
        locale: Qt.locale("en_US")
        inputDateFormat: "yyyy-MM-dd"
        onAcceptedRange: (start, end) => {
            root.acceptedRanges++
            root.startDate = start
            root.endDate = end
        }
    }
}
