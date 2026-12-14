"""Attach Meshy's two armature clips to the textured rig without re-encoding its maps."""
import json
import struct
import sys
from math import cos, sin
from pathlib import Path


def read(path):
    data = Path(path).read_bytes()
    magic, version, size, n, kind = struct.unpack_from("<4sIII4s", data)
    if (magic, version, size, kind) != (b"glTF", 2, len(data), b"JSON"):
        raise ValueError(f"Invalid GLB: {path}")
    doc = json.loads(data[20:20+n])
    if len(doc["buffers"]) != 1 or data[24+n:28+n] != b"BIN\x00":
        raise ValueError("Expected a self-contained GLB")
    return doc, data[28+n:]


def close_gauntlets(doc, blob):
    """Curl the free fingers on this specific A-pose. Meshy has no finger joints."""
    attributes = doc["meshes"][0]["primitives"][0]["attributes"]
    data = bytearray(blob)

    def start(key):
        accessor = doc["accessors"][attributes[key]]
        view = doc["bufferViews"][accessor["bufferView"]]
        assert accessor["componentType"] == 5126 and "byteStride" not in view
        return view.get("byteOffset", 0) + accessor.get("byteOffset", 0)

    pos, normal, tangent = map(start, ("POSITION", "NORMAL", "TANGENT"))
    for i in range(doc["accessors"][attributes["POSITION"]]["count"]):
        offset = pos + 12*i
        x, y, _ = struct.unpack_from("<fff", data, offset)
        if not (abs(x) > .44 and .86 < y < 1.017):
            continue
        side = 1 if x > 0 else -1
        # Leave the opposing thumb in place. Preserve each knuckle's radius.
        angle = min(2.84, (1.017-y)*24) * min(1., max(0., (abs(x)-.516)/.032))
        radius = max(.018, abs(x)-.535)
        if not angle:
            continue
        struct.pack_into("<ff", data, offset, side*(.535+radius*cos(angle)), 1.017-radius*sin(angle))
        for at in (normal + 12*i, tangent + 16*i):
            u, v = struct.unpack_from("<ff", data, at)
            struct.pack_into("<ff", data, at, u*cos(angle)+side*v*sin(angle), v*cos(angle)-side*u*sin(angle))
    return bytes(data)


def grip(doc, blob, both):
    """Bend the distal part of the glove around the grip in bind space."""
    skin = doc["skins"][0]
    data = bytearray(blob)

    def offset(accessor):
        a = doc["accessors"][accessor]
        view = doc["bufferViews"][a["bufferView"]]
        assert a["componentType"] == 5126 and "byteStride" not in view
        return view.get("byteOffset", 0) + a.get("byteOffset", 0)

    joints = {}
    for i, j in enumerate(skin["joints"]):
        m = struct.unpack_from("<16f", data, offset(skin["inverseBindMatrices"]) + 64*i)
        joints[doc["nodes"][j]["name"].split(":")[-1].split("_")[-1]] = [
            -sum(m[4*axis+k]*m[12+k] for k in range(3)) for axis in range(3)]
    attr = doc["meshes"][0]["primitives"][0]["attributes"]
    pos, normal, tangent = [offset(attr[k]) for k in ("POSITION", "NORMAL", "TANGENT")]
    for side, name in [(-1, "RightHand"), (1, "LeftHand")]:
        if side == 1 and not both:
            continue
        x, y, z = joints[name]
        tip = joints[name+"Middle4"]
        length = min(.26, max(.16, sum((a-b)**2 for a, b in zip(joints[name], tip, strict=True))**.5))
        for i in range(doc["accessors"][attr["POSITION"]]["count"]):
            at = pos + 12*i
            u, v, w = struct.unpack_from("<fff", data, at)
            depth = (y-v)/length
            radial = (u-x)*side/length
            if not (.37 < depth < 1.4 and -.25 < radial < .96 and abs(w-z) < length):
                continue
            angle = min(2.74, (depth-.37)*4.65)*min(1., max(0., (radial+.18)*4.))
            radius = (.17+radial-.25)*length
            # Preserve thickness while rolling the finger pad around the handle.
            cx = x + side*(.08*length + radius*cos(angle))
            cy = y - .37*length - radius*sin(angle)
            blend = min(1., angle*1.5)
            struct.pack_into("<ff", data, at, u+(cx-u)*blend, v+(cy-v)*blend)
            for start in (normal+12*i, tangent+16*i):
                a, b = struct.unpack_from("<ff", data, start)
                struct.pack_into("<ff", data, start, a*cos(angle)+side*b*sin(angle), b*cos(angle)-side*a*sin(angle))
    return bytes(data)


def pack(rig, walk, run, output):
    doc, blob = read(rig)
    if Path(output).stem == "horse":
        # Quadruped motion is driven by steed.gd on the unmodified skeleton.
        Path(output).write_bytes(Path(rig).read_bytes())
        return
    if Path(output).stem == "vanguard":
        blob = close_gauntlets(doc, blob)
    elif Path(output).stem not in ("treant", "villager", "golem"):
        blob = grip(doc, blob, Path(output).stem.startswith("shooter") or Path(output).stem == "soldier")
    joints = {node["name"]: i for i, node in enumerate(doc["nodes"])}
    doc["animations"] = []
    for name, path in [("walk", walk), ("run", run)]:
        clip, payload = read(path)
        animation, = clip["animations"]
        animation["name"] = name
        for channel in animation["channels"]:
            target = channel["target"]
            target["node"] = joints[clip["nodes"][target["node"]]["name"]]
        for sampler in animation["samplers"]:
            for field in ("input", "output"):
                sampler[field] += len(doc["accessors"])
        for accessor in clip["accessors"]:
            accessor["bufferView"] += len(doc["bufferViews"])
        for view in clip["bufferViews"]:
            view["byteOffset"] = view.get("byteOffset", 0) + len(blob)
        doc["accessors"].extend(clip["accessors"])
        doc["bufferViews"].extend(clip["bufferViews"])
        doc["animations"].append(animation)
        blob += payload
    doc["buffers"][0]["byteLength"] = len(blob)
    header = json.dumps(doc, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    with Path(output).open("wb") as stream:
        stream.write(struct.pack("<4sIII4s", b"glTF", 2, 28+len(header)+len(blob), len(header), b"JSON"))
        stream.write(header)
        stream.write(struct.pack("<I4s", len(blob), b"BIN\x00"))
        stream.write(blob)


if __name__ == "__main__":
    pack(*sys.argv[1:])
