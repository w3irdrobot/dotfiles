import QtQuick
import org.kde.kwin
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: root

    function showNumbers(show: bool): void {
        // The stock pager's displayedText choices are Number (0), Name (1), None (2).
        const mode = show ? 0 : 2;
        const script = `
            for (const panel of panels()) {
                if (panel.location !== "top") continue;
                for (const pager of panel.widgets("org.kde.plasma.pager")) {
                    pager.currentConfigGroup = ["General"];
                    pager.writeConfig("displayedText", ${mode});
                }
            }`;
        DBus.SessionBus.asyncCall({
            service: "org.kde.plasmashell", path: "/PlasmaShell",
            iface: "org.kde.PlasmaShell", member: "evaluateScript",
            arguments: [script]
        });
    }

    Connections {
        target: Workspace
        function onCurrentDesktopChanged() {
            if (!hideTimer.running) root.showNumbers(true);
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: 1000
        onTriggered: root.showNumbers(false)
    }
}
