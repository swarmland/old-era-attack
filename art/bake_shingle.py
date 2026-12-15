"""Cycles bake of a tileable beach of water-worn stones and sand.

blender -b --factory-startup -P art/bake_shingle.py
Optional arguments after -- are output path, resolution and samples.
"""
import math
import random
import sys
from pathlib import Path

import bpy
import numpy as np

SIZE = 3.8
rng = random.Random(90832)
uniform = rng.uniform
vertices, faces, colors = [], [], []


def stone(x, y, r, sides):
    angle = uniform(0,math.tau)
    c, s = math.cos(angle), math.sin(angle)
    w = r*uniform(.54,.97)
    h = w*uniform(.35,.87)
    slope = uniform(-.21,.23)
    rock = rng.choice([(.28,.21,.14),(.42,.379,.32),(.248,.207,.19),
                       (.18,.163,.133),(.13,.137,.151),(.205,.195,.172)])
    tone = uniform(.61,1.14)
    shape = []
    for i in range(sides):
        a = math.tau*(i+uniform(-.17,.17))/sides
        radius = uniform(.79,1.17)
        shape.append((radius*math.cos(a)*r, radius*math.sin(a)*w, uniform(.72,1.12)))
    rings = [(1.,-.17),(.89,.37),(.6,.81),(.27,.98)] if sides>6 else [(1.,-.15),(.8,.48),(.37,.86)]
    for tx in (x,x-math.copysign(SIZE,x)):
        for ty in (y,y-math.copysign(SIZE,y)):
            if max(abs(tx),abs(ty))>SIZE/2+3*r: continue
            for j,(width,lift) in enumerate(rings):
                base = len(vertices)
                for i,(u,v,k) in enumerate(shape):
                    vertices.append((tx+(u*c-v*s)*width,ty+(u*s+v*c)*width,
                                     h*(lift*k+slope*u/r*width)))
                    colors.append([tone*ch*(.79+.19*k+.1*lift) for ch in rock]+[1.])
                    if j:
                        a, b = base+i, base+(i+1)%sides
                        faces.append((a-sides,b-sides,b,a))
            faces.append(tuple(range(base,base+sides)))


def surface(name, base, tint=False):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    tree = mat.node_tree
    bsdf = tree.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = .91
    noise = tree.nodes.new("ShaderNodeTexNoise")
    noise.inputs['Scale'].default_value = 219.
    noise.inputs['Detail'].default_value = 3.
    bump = tree.nodes.new("ShaderNodeBump")
    bump.inputs['Strength'].default_value = .58
    bump.inputs['Distance'].default_value = .006
    tree.links.new(noise.outputs['Fac'],bump.inputs['Height'])
    tree.links.new(bump.outputs['Normal'],bsdf.inputs['Normal'])
    mix = tree.nodes.new("ShaderNodeMixRGB")
    mix.blend_type = 'MULTIPLY'
    mix.inputs[0].default_value = .72
    mix.inputs[1].default_value = (*base,1.)
    if tint:
        attr = tree.nodes.new("ShaderNodeAttribute")
        attr.attribute_name = 'Grain'
        tree.links.new(attr.outputs['Color'],mix.inputs[1])
    tree.links.new(noise.outputs['Fac'],mix.inputs[2])
    tree.links.new(mix.outputs[0],bsdf.inputs['Base Color'])
    return mat


def bake(target, resolution, samples):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 3
    scene.render.resolution_percentage = 100
    scene.render.resolution_x = scene.render.resolution_y = resolution
    scene.render.threads_mode = 'FIXED'
    scene.render.threads = 5
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGB'
    scene.render.filepath = str(target)
    scene.view_settings.view_transform = 'Standard'
    scene.world = bpy.data.worlds.new("Diffuse sky")
    scene.world.color = (.74,.79,.85)
    bpy.ops.object.camera_add(location=(0,0,5))
    scene.camera = bpy.context.object
    scene.camera.data.type = 'ORTHO'
    scene.camera.data.ortho_scale = SIZE
    bpy.ops.object.light_add(type='SUN', rotation=(.44,-.72,-.25))
    sun = bpy.context.object.data
    sun.angle = .36
    sun.energy = 2.15
    sun.color = (1.,.914,.8)
    bpy.ops.mesh.primitive_plane_add(size=SIZE*1.6)
    bpy.context.object.data.materials.append(surface('Sand',(.38,.295,.211)))
    for count,low,high,sides in [(213,.049,.14,11),(2010,.016,.057,8),(14800,.004,.024,5)]:
        for _ in range(count):
            x,y = [uniform(-.5,.5) for _ in range(2)]
            bank = math.sin(math.tau*(2*x+y))+.49*math.sin(math.tau*(x-3*y))
            if bank<uniform(-2.1,-.18): continue
            stone(x*SIZE,y*SIZE,uniform(low,high),sides)
    mesh = bpy.data.meshes.new('Shingle')
    mesh.from_pydata(vertices,[],faces)
    attr = mesh.color_attributes.new(name='Grain',type='FLOAT_COLOR',domain='POINT')
    attr.data.foreach_set('color',np.asarray(colors,dtype=np.float32).ravel())
    mesh.materials.append(surface("Pebbles",(.19,.18,.17),True))
    scene.collection.objects.link(bpy.data.objects.new("Beach",mesh))
    print("Beach faces",len(mesh.polygons),flush=True)
    bpy.ops.render.render(write_still=True)


if __name__=='__main__':
    args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    output = Path(args[0]).resolve() if args else Path(__file__).parent/'surfaces'/'shingle.png'
    bake(output,int(args[1]) if len(args)>1 else 2048,int(args[2]) if len(args)>2 else 256)
