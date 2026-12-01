"""Set Kestrel's launcher and screen-lock shortcuts in the running Plasma session."""
import dbus


# KGlobalAccel passes each QKeySequence as a struct with four key slots.
SUPER = ([0x01000022, 0, 0, 0],)
META_MODIFIER = 0x10000000
SUPER_ESC = ([META_MODIFIER | 0x01000000, 0, 0, 0],)
SUPER_L = ([META_MODIFIER | ord("L"), 0, 0, 0],)


def move_shortcut(accel, key, source, target, replace=None):
    source_keys = accel.shortcutKeys(source)
    target_keys = accel.shortcutKeys(target)
    wanted = [binding for binding in target_keys if binding != replace]
    if key not in wanted:
        wanted.append(key)
    if key in source_keys:
        accel.setForeignShortcutKeys(source, [binding for binding in source_keys if binding != key])
    try:
        if wanted != target_keys:
            accel.setForeignShortcutKeys(target, wanted)
            if sorted(accel.shortcutKeys(target)) != sorted(wanted):
                raise RuntimeError(f"Plasma could not set the shortcut for {target[:2]}")
    except (dbus.DBusException, RuntimeError):
        accel.setForeignShortcutKeys(target, target_keys)
        if key in source_keys:
            accel.setForeignShortcutKeys(source, source_keys)
        raise


def main():
    bus = dbus.SessionBus()
    accel = dbus.Interface(
        bus.get_object("org.kde.kglobalaccel", "/kglobalaccel"), "org.kde.KGlobalAccel"
    )
    launcher = ["plasmashell", "activate application launcher", "", ""]
    runner = ["org.kde.krunner.desktop", "_launch", "", ""]
    monitor = ["org.kde.plasma-systemmonitor.desktop", "_launch", "", ""]
    lock = ["ksmserver", "Lock Session", "", ""]
    move_shortcut(accel, SUPER, launcher, runner)
    move_shortcut(accel, SUPER_ESC, monitor, lock, replace=SUPER_L)


if __name__ == "__main__":
    main()
