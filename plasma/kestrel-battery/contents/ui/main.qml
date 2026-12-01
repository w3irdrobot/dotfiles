import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.battery

PlasmoidItem {
    BatteryControlModel { id: battery }

    Plasmoid.status: battery.hasCumulative ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    PlasmaComponents.Label {
        anchors.centerIn: parent
        width: parent.width + Kirigami.Units.smallSpacing
        text: battery.state === BatteryControlModel.Charging ? i18n("ϟ%1%", battery.percent) : i18n("%1%", battery.percent)
        fontSizeMode: Text.HorizontalFit
        horizontalAlignment: Text.AlignHCenter
    }
}
