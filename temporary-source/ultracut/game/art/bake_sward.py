"""Tile a patch of bent meadow grass and bake the fine self-shadowing in Cycles.

blender --background --factory-startup --python art/bake_sward.py
Optional arguments after -- are output PNG, side length and Cycles samples.
"""
import math
import random
import sys
from math import cos, pi, sin, tau
from pathlib import Path

import bpy
import numpy as np

WIDTH = 4.8
HALF = WIDTH/2
rng = random.Random(5819)
uniform = rng.uniform
vertices = []
faces = []
pigment = []


def ribbon(start, direction, length, width, color, lean, bend, rolled):
    """Folded blades taper and curl toward the prevailing wind."""
    a, b, h = start
    x, y = cos(direction), sin(direction)
    base = len(vertices)
    for t, size in [(0, .53), (.42, 1.), (.76, .61), (1., .027)]:
        sway = length*(lean*t*t+.07*t)
        wind = .17*length*t*t
        px, py = a+x*sway+wind, b+y*sway+.38*wind
        z = h+length*t*(1.-bend*t*t)
        angle = direction+rolled*(t-.24)
        w = width*size
        for side in [-1,1]:
            vertices.append((px-side*w*sin(angle), py+side*w*cos(angle), z+side*w*rolled*.37))
            strength = (.43+t*.79)*(.94+.06*side)
            pigment.append((color[0]*strength, color[1]*strength, color[2]*strength*.96, 1.))
    for j in range(base, base+6, 2):
        faces.append((j, j+1, j+3, j+2))


def rosette(a, b, radius, h, petals, color):
    start = uniform(-pi,pi)
    for i in range(petals):
        angle = start+tau*i/petals
        size = radius*uniform(.72,1.15)
        idx = len(vertices)
        for j, u, v, z in [(0,.04,0,0), (1,.69,-.25,.21), (2,1.,.04,.27), (3,.72,.27,.16), (4,.61,0,.32)]:
            vertices.append((a+size*(u*cos(angle)-v*sin(angle)), b+size*(u*sin(angle)+v*cos(angle)), h+size*z))
            pigment.append(tuple(k*(1.16 if j==4 else .77) for k in color)+(1.,))
        for j in range(4):
            faces.append((idx+j, idx+(j+1)%4, idx+4))


def patch(a, b, kind):
    # Low-frequency variation wraps at the cell borders.
    cover = sin(a*tau/WIDTH*3+sin(b*tau/WIDTH*2))*cos((a+b)*tau/WIDTH*2)
    vigor = uniform(.65,1.2)+cover*.38
    if kind==0:
        if rng.random()>.88+cover*.24: return
        radius = uniform(.06,.19)*vigor
        amber = rng.random()+cover*.15
        hue = (.126,.201,.05) if amber<.47 else ((.21,.232,.065) if amber<.9 else (.331,.255,.112))
        for _i in range(rng.randint(7,16)):
            angle = uniform(-pi,pi)
            reach = uniform(.013,.069)
            length = radius*uniform(.58,1.34)
            c = tuple(k*uniform(.86,1.14) for k in hue)
            ribbon((a+reach*cos(angle),b+reach*sin(angle),-.006),angle,length,
                   uniform(.0025,.0062),c,uniform(.23,.82),uniform(.1,.49),uniform(-1.4,1.4))
    elif kind==1:
        rosette(a,b,uniform(.038,.09),uniform(.036,.085),rng.randint(5,9),(.081,.162,.041))
    elif kind==2:
        for _i in range(rng.randint(3,7)):
            tint = (.95,.61,.069) if rng.random()<.34 else (.83,.817,.68)
            rosette(a+uniform(-.1,.1),b+uniform(-.1,.1),uniform(.011,.022),uniform(.14,.205),8,tint)
    else:
        for _i in range(rng.randint(2,5)):
            ribbon((a,b,.013),uniform(-1.4,1.4),uniform(.075,.17),uniform(.002,.005),
                   (.41,.29,.145),uniform(.8,1.3),.91,.2)


def sow(count, kind):
    # Replicate the same geometry on both sides of a seam, including its shadow.
    for _ in range(count):
        x, y = uniform(-HALF,HALF), uniform(-HALF,HALF)
        first = len(vertices)
        start = len(faces)
        patch(x,y,kind)
        n, m = len(vertices), len(faces)
        for dx in [0., -math.copysign(WIDTH,x)]:
            if dx and abs(x)<HALF-.66: continue
            for dy in [0., -math.copysign(WIDTH,y)]:
                if not dx and not dy or dy and abs(y)<HALF-.56: continue
                shift = len(vertices)-first
                vertices.extend((a+dx,b+dy,h) for a,b,h in vertices[first:n])
                pigment.extend(pigment[first:n])
                faces.extend(tuple(i+shift for i in f) for f in faces[start:m])


def material(name, color):
    paint = bpy.data.materials.new(name)
    if not paint.node_tree: paint.use_nodes = True
    tree = paint.node_tree
    shader = tree.nodes.get("Principled BSDF")
    shader.inputs["Roughness"].default_value = .84
    shader.inputs["Base Color"].default_value = (*color,1.)
    return paint, shader


def bake(target, pixels, samples):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.max_bounces = 2
    scene.cycles.use_denoising = False
    scene.render.resolution_percentage = 100
    scene.render.resolution_x = scene.render.resolution_y = pixels
    scene.render.threads_mode = 'FIXED'
    scene.render.threads = 6
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGB'
    scene.render.filepath = str(target)
    scene.view_settings.view_transform = 'Standard'
    world = bpy.data.worlds.new("Skylight")
    world.color = (.69,.75,.83)
    scene.world = world
    bpy.ops.object.camera_add(location=(0,0,6))
    scene.camera = bpy.context.object
    scene.camera.data.type = 'ORTHO'
    scene.camera.data.ortho_scale = WIDTH
    bpy.ops.object.light_add(type='SUN', rotation=(.62,-.72,-.2))
    sun = bpy.context.object.data
    sun.angle = .20
    sun.energy = 2.4
    sun.color = (1.,.88,.7)
    bpy.ops.mesh.primitive_plane_add(size=WIDTH*1.65)
    earth, _ = material("Humus",(.119,.094,.052))
    bpy.context.object.data.materials.append(earth)
    sow(7900,0)
    sow(1000,1)
    sow(37,2)
    sow(1460,3)
    mesh = bpy.data.meshes.new('Sward')
    mesh.from_pydata(vertices,[],faces)
    color = mesh.color_attributes.new(name='Growth', type='FLOAT_COLOR', domain='POINT')
    color.data.foreach_set('color',np.asarray(pigment, dtype=np.float32).ravel())
    vertices.clear()
    pigment.clear()
    faces.clear()
    canopy, shader = material("Blades",(.18,.205,.065))
    attr = canopy.node_tree.nodes.new('ShaderNodeAttribute')
    attr.attribute_name = 'Growth'
    canopy.node_tree.links.new(attr.outputs['Color'],shader.inputs['Base Color'])
    mesh.materials.append(canopy)
    scene.collection.objects.link(bpy.data.objects.new("Lea",mesh))
    print('Meadow faces',len(mesh.polygons),flush=True)
    bpy.ops.render.render(write_still=True)


if __name__ == '__main__':
    args = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    output = Path(args[0]).resolve() if args else Path(__file__).parent/'surfaces'/'sward.png'
    bake(output,int(args[1]) if len(args)>1 else 2048,int(args[2]) if len(args)>2 else 64)
