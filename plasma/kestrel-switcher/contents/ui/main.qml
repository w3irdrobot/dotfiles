import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kwin as KWin
import org.kde.plasma.components as Components
import org.kde.plasma.core as PlasmaCore

KWin.TabBoxSwitcher {
    id: switcher

    PlasmaCore.Dialog {
        visible: switcher.visible
        location: PlasmaCore.Types.Floating
        flags: Qt.ToolTip | Qt.X11BypassWindowManagerHint
        x: switcher.screenGeometry.x + (switcher.screenGeometry.width - width) / 2
        y: switcher.screenGeometry.y + (switcher.screenGeometry.height - height) / 2

        mainItem: GridView {
            id: grid
            readonly property int gap: Kirigami.Units.smallSpacing
            readonly property int availableWidth: Math.floor(switcher.screenGeometry.width * 0.9)
            readonly property int maxColumns: Math.max(1, Math.floor(availableWidth / cellWidth))
            readonly property int rows: Math.max(1, Math.ceil(count / maxColumns))
            readonly property int columns: Math.max(1, Math.ceil(count / rows))

            cellWidth: Math.max(1, Math.min(14 * Kirigami.Units.gridUnit, availableWidth))
            cellHeight: Math.ceil(cellWidth * 9 / 16) + 3 * Kirigami.Units.gridUnit
            width: columns * cellWidth
            height: Math.min(rows * cellHeight, switcher.screenGeometry.height * 0.8)
            clip: true
            focus: true
            model: switcher.model
            currentIndex: switcher.currentIndex
            keyNavigationWraps: true
            highlightMoveDuration: 0
            onCurrentIndexChanged: if (currentIndex >= 0) switcher.currentIndex = currentIndex

            delegate: MouseArea {
                id: tile
                required property int index
                required property var windowId
                required property var icon
                required property string caption
                readonly property string desktopId: preview.client?.desktopFileName ?? ""
                width: grid.cellWidth
                height: grid.cellHeight
                Accessible.role: Accessible.ListItem
                Accessible.name: caption
                onClicked: switcher.model.activate(index)

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: grid.gap
                    color: Kirigami.Theme.backgroundColor
                    radius: Kirigami.Units.cornerRadius
                    border.width: 1
                    border.color: tile.GridView.isCurrentItem ? Kirigami.Theme.focusColor : Kirigami.Theme.alternateBackgroundColor

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 2 * grid.gap
                        spacing: grid.gap

                        KWin.WindowThumbnail {
                            id: preview
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 0
                            wId: tile.windowId
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: grid.gap
                            Kirigami.Icon {
                                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                                source: tile.icon
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                Components.Label {
                                    Layout.fillWidth: true
                                    text: desktopEntry.location.toString() ? desktopEntry.value("Name", "") : ""
                                    visible: text.length > 0 && text !== tile.caption
                                    font.bold: true
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText

                                    Settings {
                                        id: desktopEntry
                                        category: "Desktop Entry"
                                        location: {
                                            if (!tile.desktopId) return "";
                                            if (tile.desktopId.startsWith("/") && tile.desktopId.endsWith(".desktop"))
                                                return Qt.resolvedUrl(tile.desktopId);
                                            return StandardPaths.locate(StandardPaths.ApplicationsLocation,
                                                tile.desktopId.replace(/\.desktop$/, "") + ".desktop");
                                        }
                                    }
                                }
                                Components.Label {
                                    Layout.fillWidth: true
                                    text: tile.caption
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
