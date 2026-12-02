import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

RowLayout {
    id: indicator

    required property string iconName
    required property int level
    required property int maximum
    required property string caption
    required property string valueText
    required property bool brightness
    spacing: Kirigami.Units.smallSpacing * 2

    Kirigami.Icon {
        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        source: indicator.brightness ? "brightness-high"
              : indicator.iconName + (Application.layoutDirection === Qt.RightToLeft ? "-rtl" : "")
        isMask: true
        color: indicator.brightness ? "#e5bf8d" : Kirigami.Theme.textColor
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: 16 * Kirigami.Units.gridUnit
            visible: text.length > 0
            text: indicator.caption
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font: Kirigami.Theme.smallFont
        }

        PlasmaComponents.ProgressBar {
            id: progress
            Layout.fillWidth: true
            Layout.preferredWidth: 9 * Kirigami.Units.gridUnit
            implicitHeight: Kirigami.Units.smallSpacing
            padding: 0
            from: 0
            to: indicator.maximum
            value: indicator.level

            background: Rectangle {
                radius: height / 2
                color: "#3b4859"
            }
            contentItem: Item {
                Rectangle {
                    anchors.left: parent.left
                    width: parent.width * progress.position
                    height: parent.height
                    radius: height / 2
                    color: "#93b1cc"
                }
            }
        }
    }

    PlasmaComponents.Label {
        id: percentage
        Layout.minimumWidth: valueWidth.advanceWidth
        horizontalAlignment: Text.AlignRight
        text: indicator.valueText
        textFormat: Text.PlainText
        font: Kirigami.Theme.smallFont
        color: indicator.level > 125 ? Kirigami.Theme.negativeTextColor
             : indicator.level > 100 ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor

        TextMetrics {
            id: valueWidth
            font: percentage.font
            text: i18nc("Percentage value", "%1%", indicator.maximum)
        }
    }
}
