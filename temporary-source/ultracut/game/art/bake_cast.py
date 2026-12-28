"""Bake soft, short-range occlusion for the moving cast in Blender's BVH."""
import json
import math
import struct
import sys
from pathlib import Path

from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROOT = Path(__file__).parent / "champions"
SAMPLES = 20


def bake(path):
    raw = path.read_bytes()
    size, = struct.unpack_from("<I", raw, 12)
    doc = json.loads(raw[20:20+size])

    def rows(index, fmt):
        attr = doc["accessors"][index]
        view = doc["bufferViews"][attr["bufferView"]]
        assert "byteStride" not in view
        start = 28+size+view.get("byteOffset", 0)+attr.get("byteOffset", 0)
        return struct.iter_unpack(fmt, raw[start:start+attr["count"]*struct.calcsize(fmt)])

    points, normals, faces, counts = [], [], [], []
    for prim in doc["meshes"][0]["primitives"]:
        offset = len(points)
        attr = prim["attributes"]
        points.extend(Vector(p) for p in rows(attr["POSITION"], "<3f"))
        normals.extend(Vector(n).normalized() for n in rows(attr["NORMAL"], "<3f"))
        component = doc["accessors"][prim["indices"]]["componentType"]
        ids = [offset+i for i, in rows(prim["indices"], {5123: "<H", 5125: "<I"}[component])]
        faces.extend(zip(ids[::3], ids[1::3], ids[2::3], strict=True))
        counts.append(len(points)-offset)
    tree = BVHTree.FromPolygons(points, faces, all_triangles=True)
    rays = []
    for i in range(SAMPLES):
        radius = math.sqrt((i+.5)/SAMPLES)
        angle = i*2.39996323
        rays.append(Vector((radius*math.cos(angle), radius*math.sin(angle), math.sqrt(1-radius**2))))
    up = Vector((0, 0, 1))
    shades = []
    for p, normal in zip(points, normals, strict=True):
        start = p+normal*.002
        basis = up.rotation_difference(normal).to_matrix()
        blocked = 0.
        for ray in rays:
            distance = tree.ray_cast(start, basis @ ray, .17)[3]
            if distance is not None:
                blocked += (1-distance/.17)**2
        shades.append(blocked/SAMPLES)
    # Low-pass noisy creases without blurring UVs or modifying skin weights.
    sums = [0.] * len(points)
    degree = [0] * len(points)
    for a, b, c in faces:
        for i, j in ((a, b), (b, c), (c, a)):
            sums[i] += shades[j]
            degree[i] += 1
    result = bytes(round(255*(1-.68*s-.32*sums[i]/max(1, degree[i]))) for i, s in enumerate(shades))
    header = struct.pack("<4sI", b"CFA1", len(counts)) + struct.pack(f"<{len(counts)}I", *counts)
    path.with_suffix(".shade").write_bytes(header+result)
    print(path.stem, counts, flush=True)


if __name__ == "__main__":
    names = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    for file in sorted(ROOT.glob("*.glb")):
        if not names or file.stem in names:
            bake(file)
