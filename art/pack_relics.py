"""Fit the three original Meshy exports to the game's hand space."""
import json
import struct
import subprocess
import sys
from pathlib import Path

import numpy as np
from pack_champion import read

FITS = {
    "arc-carbine": (.65, (0, -.044, -.15)),
    "ember-orb": (.144, (0, 0, 0)),
    "tide-staff": (1.06, (-.008, .008, 0)),
}


def pack(folder, name, scale, offset):
    doc, source = read(folder / (name + ".glb"))
    views = doc["bufferViews"]
    assert [img["bufferView"] for img in doc["images"]] == [4, 5, 6] and len(views) == 7
    blob = bytearray(source[:views[4]["byteOffset"]])
    attrs = doc["meshes"][0]["primitives"][0]["attributes"]
    for key in ("POSITION", "NORMAL"):
        a = doc["accessors"][attrs[key]]
        view = views[a["bufferView"]]
        assert a["componentType"] == 5126 and a["type"] == "VEC3" and "byteStride" not in view
        start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        xyz = np.frombuffer(blob, "<f4", a["count"] * 3, start).reshape(-1, 3)
        if name == "arc-carbine":
            xyz[:] = xyz[:, [2, 1, 0]] * (-1, 1, 1)
        if key == "POSITION":
            xyz[:] = xyz * scale + offset
        a["min"], a["max"] = xyz.min(0).tolist(), xyz.max(0).tolist()
        del xyz
    for img in doc["images"]:
        view = views[img["bufferView"]]
        start = view["byteOffset"]
        size = "2048" if img["bufferView"] == 5 else "1024"
        data = subprocess.check_output(
            ["magick", "-", "-resize", f"{size}x{size}>", "-strip",
             "-sampling-factor", "4:4:4", "-quality", "94", "jpg:-"],
            input=source[start:start + view["byteLength"]])
        img["mimeType"] = "image/jpeg"
        view.update(byteOffset=len(blob), byteLength=len(data))
        blob.extend(data)
        blob.extend(bytes(-len(blob) % 4))
    doc["buffers"][0]["byteLength"] = len(blob)
    header = json.dumps(doc, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    path = Path(__file__).parent / "armory" / (name + ".glb")
    path.write_bytes(struct.pack("<4sIII4s", b"glTF", 2, 28 + len(header) + len(blob),
                                 len(header), b"JSON") + header +
                     struct.pack("<I4s", len(blob), b"BIN\0") + blob)


if __name__ == "__main__":
    for item, fit in FITS.items():
        pack(Path(sys.argv[1]), item, *fit)
