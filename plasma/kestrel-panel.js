// Run inside plasmashell with the displays to configure connected.
const batteryId = "org.w3irdrobot.kestrel.battery";
if (!knownWidgetTypes.includes(batteryId)) {
    throw new Error("Run dotfiles switch to install the Kestrel battery widget first.");
}

function widget(panel, name) {
    return panel.widgets(name)[0] || panel.addWidget(name);
}

function configureTray(tray) {
    const shown = ["Bitwarden_status_icon_1"];
    const hidden = ["discord_status_icon_1", "Element_status_icon_1", "org.kde.plasma.battery"];
    const managed = shown.concat(hidden);
    tray.currentConfigGroup = ["General"];
    tray.writeConfig("showAllItems", false);
    for (const [key, items] of [["shownItems", shown], ["hiddenItems", hidden], ["disabledStatusNotifiers", []]]) {
        const existing = String(tray.readConfig(key, "")).split(",");
        const other = existing.filter(id => id && !managed.includes(id));
        tray.writeConfig(key, other.concat(items).join(","));
    }
}

function configurePanel(panel) {
    panel.location = "top";
    panel.floating = false;
    panel.height = 32;
    panel.lengthMode = "fill";

    const pager = widget(panel, "org.kde.plasma.pager");
    pager.currentConfigGroup = ["General"];
    pager.writeConfig("displayedText", 0);
    pager.writeConfig("showWindowOutlines", false);
    pager.writeConfig("showWindowIcons", false);

    const tasks = widget(panel, "org.kde.plasma.icontasks");
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", "");
    tasks.writeConfig("fill", false);
    tasks.writeConfig("showOnlyCurrentDesktop", true);

    const clock = widget(panel, "org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", true);
    clock.writeConfig("dateFormat", "custom");
    clock.writeConfig("customDateFormat", "ddd MMM d");
    clock.writeConfig("dateDisplayFormat", 1);
    clock.writeConfig("autoFontAndSize", false);
    clock.writeConfig("fontSize", 10);
    clock.writeConfig("fontWeight", 400);

    const tray = widget(panel, "org.kde.plasma.systemtray");
    configureTray(tray);
    const battery = widget(panel, batteryId);
    const spacerId = "org.kde.plasma.panelspacer";
    const spacers = panel.widgets(spacerId);
    const left = spacers[0] || panel.addWidget(spacerId);
    const right = spacers[1] || panel.addWidget(spacerId);
    const order = [pager, tasks, left, clock, right, tray, battery];
    order.forEach((item, index) => { item.index = index; });
}

for (let screen = 0; screen < screenCount; ++screen) {
    const existing = panels().filter(panel => panel.screen === screen);
    let panel = existing.find(panel => panel.location === "top")
        || existing.find(panel => panel.widgets("org.kde.plasma.icontasks").length);
    if (!panel) {
        panel = new Panel();
        panel.screen = screen;
    }
    configurePanel(panel);
}
