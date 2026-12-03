"""Build Kestrel's static and animated Xcursor shapes from one drawing."""

from pathlib import Path
from subprocess import run
import sys


ARTWORK = Path(__file__).with_name("pointer.svg").read_text()
# Duration in milliseconds and feather angles, from tucked to fanned and back.
FLICK = [
    (1100, (24, -20, 0)),
    (40, (27, -36, -4)),
    (40, (31, -56, -8)),
    (70, (33, -65, -10)),
    (50, (29, -45, -6)),
    (50, (26, -28, -2)),
]


def build_cursor(directory, name, frames, aliases):
    entries = []
    for size in (16, 24, 32, 36, 48, 60, 64, 72, 96):
        hotspot = round(size / 24)
        for index, (duration, angles) in enumerate(frames):
            feathers = "".join(
                f'<use xlink:href="#feather" transform="rotate({angle})"/>'
                for angle in angles
            )
            svg = ARTWORK.replace("<!-- tail feathers -->", feathers)
            png = f"{name}-{size}-{index}.png"
            run(["rsvg-convert", "-w", str(size), "-o", png], input=svg.encode(), check=True)
            entries.append(f"{size} {hotspot} {hotspot} {png} {duration}\n")

    run(["xcursorgen", "-", directory / name], input="".join(entries), text=True, check=True)
    for alias in aliases:
        (directory / alias).symlink_to(name)


if __name__ == "__main__":
    cursors = Path(sys.argv[1])
    build_cursor(cursors, "default", [(0, ())], ["left_ptr", "arrow", "top_left_arrow"])
    build_cursor(cursors, "progress", FLICK, [
        "wait", "watch", "half-busy", "left_ptr_watch",
        # Legacy X11 names for the busy pointer used by Breeze.
        "00000000000000020006000e7e9ffc3f",
        "08e8e1c95fe2fc01f976f1e063a24ccd",
        "3ecb610c1bf2410f44200f48c40d3599",
    ])
