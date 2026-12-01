import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.calendar as PlasmaCalendar

Item {
    id: perch

    required property PlasmaCalendar.MonthView monthView
    anchors.top: monthView.viewHeader.bottom
    width: monthView.width
    height: visible ? bird.height + Kirigami.Units.smallSpacing : 0
    visible: monthView.currentIndex === 0

    // Leave the clock's navigation buttons and the weekday labels their own space.
    Binding {
        target: perch.monthView.viewHeader.swipeView.anchors
        property: "topMargin"
        delayed: true
        value: perch.height
    }

    readonly property int weekColumn: monthView.showWeekNumbers ? 1 : 0
    readonly property int wednesday: (Locale.Wednesday - monthView.firstDayOfWeek + 7) % 7
    readonly property real dayWidth: width / (7 + weekColumn)
    readonly property real beakX: (weekColumn + wednesday + 0.5) * dayWidth

    Rectangle {
        width: parent.width
        height: 1
        y: bird.y + bird.height * 0.9
        color: "#8aa8c5"
        opacity: 0.6
    }

    Image {
        id: bird
        source: "wednesday.png"
        width: Math.min(4 * Kirigami.Units.gridUnit, 2 * perch.dayWidth)
        height: width * implicitHeight / implicitWidth
        anchors.bottom: parent.bottom
        // Face inward when Wednesday is at the far edge of the grid.
        mirror: perch.beakX + width * 0.9 > perch.width
        x: perch.beakX - width * (mirror ? 0.9 : 0.1)
        mipmap: true
        Accessible.ignored: true
    }
}
