"""Package the finished app in a drag-to-Applications disk image."""

from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from dmgbuild import build_dmg


def main():
    dist = Path(__file__).resolve().parents[2] / "dist/macos-arm64"
    app = dist / "Path of Building (PoE2).app"
    dmg = dist / "PathOfBuilding-PoE2-macos-arm64.dmg"
    subprocess.run(["codesign", "--verify", "--strict", "--deep", app], check=True)

    # Keep the last working installer until the new disk image verifies.
    with TemporaryDirectory(dir=dist) as temp:
        image = Path(temp) / dmg.name
        build_dmg(str(image), "Path of Building (PoE2)", settings={
            "files": [str(app)],
            "symlinks": {"Applications": "/Applications"},
            "icon_locations": {app.name: (145, 118), "Applications": (425, 118)},
            "window_rect": ((160, 160), (570, 285)),
            "icon_size": 112,
            "text_size": 14,
        })
        subprocess.run(["hdiutil", "verify", "-quiet", image], check=True)
        image.replace(dmg)
    print(dmg)


if __name__ == "__main__":
    main()
