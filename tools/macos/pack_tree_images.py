"""Convert connector textures in the staged macOS bundle before signing."""

from io import BytesIO
from pathlib import Path
import sys

from PIL import Image


def pack_connectors(directory: Path) -> None:
    tree = directory / "tree.lua"
    source = tree.read_text(encoding="utf-8")
    outputs = {}
    originals = sorted(directory.glob("*_orbit_*.png"))
    for path in originals:
        reference = f'"{path.name}"'
        if reference not in source:
            raise ValueError(f"Missing tree reference for {path.name}")

        # The renderer uses premultiplied RGBA. WebP can discard hidden RGB
        # under fully transparent pixels without changing the displayed art.
        buffer = BytesIO()
        with Image.open(path) as image:
            image.save(buffer, format="WEBP", lossless=True, method=4)
            with Image.open(buffer) as decoded:
                if image.size != decoded.size or image.convert("RGBa").tobytes() != decoded.convert("RGBa").tobytes():
                    raise ValueError(f"WebP changed rendered pixels for {path.name}")

        # Some active and intermediate connectors differ only in PNG metadata.
        data = buffer.getvalue()
        if data not in outputs:
            target = path.with_suffix(".webp")
            with target.open("xb") as out:
                out.write(data)
            outputs[data] = target.name
        source = source.replace(reference, f'"{outputs[data]}"')

    tree.write_text(source, encoding="utf-8")
    for path in originals:
        path.unlink()
    print(f"Packed {len(originals)} tree connectors as {len(outputs)} unique WebP images")


if __name__ == "__main__":
    bundle = Path(sys.argv[1])
    pack_connectors(bundle / "Contents/Resources/src/TreeData" / sys.argv[2])
