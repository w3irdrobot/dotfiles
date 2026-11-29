import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.battery

PlasmoidItem {
    BatteryControlModel { id: battery }

    Plasmoid.status: battery.hasCumulative ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    preferredRepresentation: fullRepresentation
    fullRepresentation: PlasmaComponents.Label {
        text: battery.state === BatteryControlModel.Charging ? i18n("ϟ %1%", battery.percent) : i18n("%1%", battery.percent)
        Layout.minimumWidth: implicitWidth
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
