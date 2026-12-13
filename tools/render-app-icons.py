#!/usr/bin/env python3
"""Render the TubeFish vector master with Inkscape 1.x (development host only)."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "icons/tubefish.svg"


def render(destination, size):
    destination.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([
        "inkscape", str(SOURCE), "--export-area-page", "--export-type=png",
        "--export-background-opacity=0", "--export-png-color-mode=RGBA_8",
        f"--export-width={size}", f"--export-height={size}",
        f"--export-filename={destination}",
    ], check=True)


if __name__ == "__main__":
    for size in (86, 108, 128, 172):
        render(ROOT / f"icons/{size}x{size}/harbour-tubefish.png", size)
    render(ROOT / "qml/pages/tube-icons/tubefish-mark.png", 172)
    print("Rendered launcher icons and in-app mark from icons/tubefish.svg.")
