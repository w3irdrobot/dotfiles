"""Move the bare Super key from Plasma's application launcher to KRunner."""
import dbus


def main():
    bus = dbus.SessionBus()
    accel = dbus.Interface(
        bus.get_object("org.kde.kglobalaccel", "/kglobalaccel"), "org.kde.KGlobalAccel"
    )
    launcher = ["plasmashell", "activate application launcher", "", ""]
    runner = ["org.kde.krunner.desktop", "_launch", "", ""]
    # KGlobalAccel encodes Qt::Key_Meta as a four-slot QKeySequence.
    meta = ([0x01000022, 0, 0, 0],)
    runner_keys = accel.shortcutKeys(runner)
    if meta in runner_keys:
        return

    launcher_keys = accel.shortcutKeys(launcher)
    if meta in launcher_keys:
        accel.setForeignShortcutKeys(launcher, [key for key in launcher_keys if key != meta])

    try:
        accel.setForeignShortcutKeys(runner, [*runner_keys, meta])
        if meta not in accel.shortcutKeys(runner):
            raise RuntimeError("Plasma could not assign Super to KRunner")
    except (dbus.DBusException, RuntimeError):
        if meta in launcher_keys:
            accel.setForeignShortcutKeys(launcher, launcher_keys)
        raise


if __name__ == "__main__":
    main()
