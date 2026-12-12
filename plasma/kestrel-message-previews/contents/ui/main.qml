import QtQml
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.notificationmanager as NotificationManager
import plasma.applet.org.kde.plasma.notifications as Notifications

PlasmoidItem {
    Plasmoid.status: PlasmaCore.Types.HiddenStatus

    readonly property int messageLineLimit: 3

    // Electron clients don't always send a freedesktop notification category.
    readonly property list<string> messagingApps: [
        "discord", "com.discordapp.discord", "element", "im.riot.riot",
        "signal", "org.signal.signal", "telegram desktop", "org.telegram.desktop",
        "proton mail", "proton-mail"
    ]

    function isMessage(popup) {
        if (popup.type !== NotificationManager.Notifications.NotificationType ||
            popup.urgency === NotificationManager.Notifications.CriticalUrgency)
            return false;
        const category = (popup.model.category || "").split(".")[0];
        return category === "im" || category === "email" ||
            messagingApps.includes(popup.desktopEntry.toLowerCase()) ||
            messagingApps.includes(popup.applicationName.toLowerCase());
    }

    function formatPopup(popup) {
        const nativeLimit = popup.modelInterface.maximumLineCount;
        if (nativeLimit !== messageLineLimit) {
            // A sender can replace a visible notification and change its urgency.
            popup.modelInterface.maximumLineCount = Qt.binding(() => isMessage(popup) ? messageLineLimit : nativeLimit);
        }
    }

    Connections {
        target: Notifications.Globals.popupInstantiator
        function onObjectAdded(index, popup) { formatPopup(popup); }
    }

    Component.onCompleted: {
        const popups = Notifications.Globals.popupInstantiator;
        for (let i = 0; i < popups.count; ++i) formatPopup(popups.objectAt(i));
    }
}
