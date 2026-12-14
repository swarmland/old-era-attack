"""Build the three household guard GLBs using the packed Meshy cast and ImageMagick."""
import json
import struct
import subprocess
from pathlib import Path

from pack_champion import read

ROOT = Path(__file__).parent / "champions"
# Torso, head, neck seam on each model, head scale, forward offset.
GUARDS = {
    "lionguard": ("king", "vanguard", 1.775, 1.67, 1.16, .033),
    "dawnwatch": ("guard", "sun_knight", 1.77, 1.665, 1.04, .018),
    "sunforge": ("stonewarden", "warden", 1.848, 1.803, 1.72, .158),
}


def view(doc, data, index):
    chunk = doc["bufferViews"][index]
    start = chunk.get("byteOffset", 0)
    return data[start:start + chunk["byteLength"]]


def values(doc, data, index):
    attr = doc["accessors"][index]
    fmt = {5121: "B", 5123: "H", 5125: "I", 5126: "f"}[attr["componentType"]]
    count = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[attr["type"]]
    raw = view(doc, data, attr["bufferView"])
    return list(struct.iter_unpack("<" + fmt * count, raw))


def bake(name, body, head, collar, chin, scale, forward):
    doc, data = read(ROOT / (body + ".glb"))
    helm, source = read(ROOT / (head + ".glb"))
    blob = bytearray()
    chunks = []

    def append(raw):
        chunks.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(raw)))
        blob.extend(raw)
        blob.extend(bytes(-len(blob) % 4))
        return len(chunks) - 1

    def texture(raw, width):
        return subprocess.run(["magick", "-", "-resize", f"{width}x{width}", "-strip",
                               "-quality", "94", "-sampling-factor", "4:4:4", "jpg:-"],
                              input=raw, capture_output=True, check=True).stdout

    # Keep the full skeleton, skin and motion tracks. Remove triangles hidden
    # under the collar without changing weights on the shoulders and cape.
    primitive = doc["meshes"][0]["primitives"][0]
    positions = values(doc, data, primitive["attributes"]["POSITION"])
    indices = doc["accessors"][primitive["indices"]]
    triangles = struct.iter_unpack("<3H", view(doc, data, indices["bufferView"]))
    kept = [tri for tri in triangles if min(positions[i][1] for i in tri) < collar]
    indices["count"] = len(kept) * 3
    # Godot compacts unused vertices. Match that order in the offline bake.
    used = sorted({index for tri in kept for index in tri})
    remap = {old: new for new, old in enumerate(used)}
    attributes = {}
    for key, index in primitive["attributes"].items():
        attr = doc["accessors"][index]
        size = doc["bufferViews"][attr["bufferView"]]["byteLength"] // attr["count"]
        attr["count"] = len(used)
        attributes[attr["bufferView"]] = size
        if key == "POSITION":
            axes = list(zip(*(positions[i] for i in used), strict=True))
            attr.update(min=list(map(min, axes)), max=list(map(max, axes)))
    maps = {image["bufferView"] for image in doc["images"]}
    for i in range(len(doc["bufferViews"])):
        raw = view(doc, data, i)
        if i == indices["bufferView"]:
            raw = b"".join(struct.pack("<3H", *(remap[j] for j in tri)) for tri in kept)
        elif i in attributes:
            size = attributes[i]
            raw = b"".join(raw[j*size:(j+1)*size] for j in used)
        elif i in maps:
            raw = texture(raw, 2048)
        append(raw)
    for image in doc["images"]:
        image["mimeType"] = "image/jpeg"

    def attribute(rows, fmt, kind, component):
        raw = b"".join(struct.pack("<" + fmt, *row) for row in rows)
        acc = dict(bufferView=append(raw), componentType=component, count=len(rows), type=kind)
        doc["accessors"].append(acc)
        return len(doc["accessors"]) - 1

    # The headdress is rigid in head space. Compact only the surviving
    # vertices, preserving the donor UV islands, normals and tangent handedness.
    donor = helm["meshes"][0]["primitives"][0]
    points = values(helm, source, donor["attributes"]["POSITION"])
    faces = values(helm, source, donor["indices"])
    vertex = {}
    ids = []
    for i in range(0, len(faces), 3):
        tri = [row[0] for row in faces[i:i+3]]
        if max(points[j][1] for j in tri) < chin:
            continue
        ids.extend((vertex.setdefault(j, len(vertex)),) for j in tri)
    joint = next(i for i, j in enumerate(doc["skins"][0]["joints"])
                 if doc["nodes"][j]["name"].endswith(":Head"))
    part = {}
    pos = [(x*scale, (y-chin)*scale+collar-.028, z*scale+forward)
           for x, y, z in (points[j] for j in vertex)]
    part["POSITION"] = attribute(pos, "3f", "VEC3", 5126)
    doc["accessors"][-1].update(min=list(map(min, zip(*pos, strict=True))), max=list(map(max, zip(*pos, strict=True))))
    for key, n in [("NORMAL", 3), ("TEXCOORD_0", 2), ("TANGENT", 4)]:
        rows = values(helm, source, donor["attributes"][key])
        part[key] = attribute([rows[j] for j in vertex], f"{n}f", f"VEC{n}", 5126)
    part["JOINTS_0"] = attribute([(joint, 0, 0, 0)] * len(pos), "4B", "VEC4", 5121)
    part["WEIGHTS_0"] = attribute([(1, 0, 0, 0)] * len(pos), "4f", "VEC4", 5126)
    faces_id = attribute(ids, "H", "SCALAR", 5123)
    doc["meshes"][0]["primitives"].append(dict(attributes=part, indices=faces_id, material=1))
    material = helm["materials"][0]
    material["name"] = name + "_helm"
    pbr = material["pbrMetallicRoughness"]
    for slot in [material["normalTexture"], pbr["baseColorTexture"], pbr["metallicRoughnessTexture"]]:
        image = helm["images"][helm["textures"][slot["index"]]["source"]]
        raw = view(helm, source, image["bufferView"])
        slot["index"] = len(doc["textures"])
        doc["textures"].append(dict(sampler=0, source=len(doc["images"])))
        doc["images"].append(dict(bufferView=append(texture(raw, 1536)), mimeType="image/jpeg"))
    doc["materials"].append(material)
    doc["bufferViews"] = chunks
    doc["buffers"][0]["byteLength"] = len(blob)
    header = json.dumps(doc, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    with (ROOT / (name + ".glb")).open("wb") as out:
        out.write(struct.pack("<4sIII4s", b"glTF", 2, 28+len(header)+len(blob), len(header), b"JSON"))
        out.write(header)
        out.write(struct.pack("<I4s", len(blob), b"BIN\x00"))
        out.write(blob)


if __name__ == "__main__":
    for key, recipe in GUARDS.items():
        bake(key, *recipe)
