"""Set the default Dolphin folder view while preserving other view preferences."""

import errno
import os
import subprocess
import tempfile
from configparser import RawConfigParser
from pathlib import Path

VIEW_ATTRIBUTE = "user.kde.fm.viewproperties#1"


def set_details(path):
    group = ["--file", str(path), "--group", "Dolphin", "--key"]
    roles = subprocess.check_output(["/usr/bin/kreadconfig6", *group, "VisibleRoles"], text=True).strip()
    # Without CustomizedDetails, Dolphin supplies Size and Modified in their default order.
    other_roles = ",".join(
        role for role in roles.split(",")
        if role and role != "CustomizedDetails" and not role.startswith("Details_")
    )
    if roles != other_roles:
        subprocess.run(["/usr/bin/kwriteconfig6", *group, "VisibleRoles", other_roles], check=True)
    subprocess.run(["/usr/bin/kwriteconfig6", *group, "ViewMode", "1"], check=True)


def main():
    data_home = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
    directory = data_home / "dolphin/view_properties/global"
    directory.mkdir(parents=True, exist_ok=True)
    settings = directory / ".directory"
    # Dolphin reads a .directory with view settings ahead of the directory's xattr.
    if settings.exists():
        groups = RawConfigParser(strict=False, delimiters=("=",), allow_no_value=True)
        groups.read(settings)
        if groups.has_section("Dolphin") or groups.has_section("Settings"):
            set_details(settings)
            return

    try:
        original = os.getxattr(directory, VIEW_ATTRIBUTE)
    except OSError as error:
        if error.errno == errno.ENOTSUP:
            set_details(settings)
            return
        if error.errno != errno.ENODATA:
            raise
        original = b""

    with tempfile.TemporaryDirectory() as scratch:
        config = Path(scratch) / "view-properties"
        config.write_bytes(original)
        set_details(config)
        updated = config.read_bytes()
    if updated != original:
        try:
            os.setxattr(directory, VIEW_ATTRIBUTE, updated)
        except OSError as error:
            if error.errno != errno.ENOSPC or original:
                raise
            set_details(settings)


if __name__ == "__main__":
    main()
