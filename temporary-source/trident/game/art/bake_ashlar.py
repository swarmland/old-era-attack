"""Tileable chipped limestone courses, lit with an overcast sky in Blender.

blender -b --factory-startup -P art/bake_ashlar.py
Optional arguments after -- are path, side length, samples and relief (for packed data).
"""
import random
import sys
from math import ceil, hypot
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector, noise

rng = random.Random(7963)
rand = rng.uniform
size = 4.8
verts, faces, colors = [], [], []


def build(x, y, width, height):
    # Unequal beds are slightly out of level and each block leans independently.
    dx, dy = rand(-.028,.028),rand(-.05,.05)
    z = rand(.032,.064)
    bevel = rand(.014,.047)
    phase = rand(0,50)
    sandy = rand(.78,1.08)
    iron = rand(.006,.048)
    base = rng.choice([(.215,.184,.152),(.173,.168,.154),(.25,.233,.193),(.191,.172,.155)])
    n,m = ceil(width/.018),ceil(height/.018)
    stone = []
    chips = []
    for _ in range(rng.randint(4,13)):
        u,v = rand(-1,1),rand(-1,1)
        if rng.random()<.5: u = 1 if u>0 else -1
        else: v = 1 if v>0 else -1
        chips.append((u*width*.5,v*height*.5,rand(.016,.099)))
    for j in range(m+1):
        for i in range(n+1):
            a,b = (i/n-.5)*width,(j/m-.5)*height
            q = Vector((a,b,phase))
            coarse,warp,tilt = noise.noise_vector(q*5.4)
            grit = noise.noise(q*39.)
            band = noise.noise(Vector((a*4.,b*25.+coarse,phase)))
            u,v = width*.5-abs(a),height*.5-abs(b)
            corner = max(0.,.041-u-v)
            edge = min(u,v)-corner*.38
            scar = max(0.,max(r-hypot(a-c,b-d) for c,d,r in chips))
            depth = max(0.,bevel-edge+warp*.012)*.69+scar*.54
            w = z+a*dx+b*dy+.017*coarse+.0035*grit+.004*band-depth
            tone = sandy*(1.+coarse*.174+band*.125+grit*.32)
            if i in (0,n) or j in (0,m): w = -.018
            stone.append(((a+warp*.008,b+tilt*.006,w),
                          ((base[0]+iron)*tone,base[1]*tone,base[2]*tone,1.)))
    for tx in (x,x-size,x+size):
        if abs(tx)>(size+width)*.5+.22: continue
        for ty in (y,y-size,y+size):
            if abs(ty)>(size+height)*.5+.22: continue
            first = len(verts)
            for (a,b,w),tint in stone:
                verts.append((tx+a,ty+b,w))
                colors.append(tint)
            for j in range(m):
                for i in range(n):
                    k = first+i+(n+1)*j
                    faces.append((k,k+1,k+n+2,k+n+1))


def encode_relief(material, normal=None):
    """Project world-space XY normals and height above mortar into one linear RGB tile."""
    tree = material.node_tree
    geometry = tree.nodes.new("ShaderNodeNewGeometry")
    remap = tree.nodes.new("ShaderNodeVectorMath")
    remap.operation = "MULTIPLY_ADD"
    remap.inputs[1].default_value = (.5,.5,.5)
    remap.inputs[2].default_value = (.5,.5,.5)
    tree.links.new(normal if normal is not None else geometry.outputs["Normal"],remap.inputs[0])
    xy = tree.nodes.new("ShaderNodeSeparateXYZ")
    tree.links.new(remap.outputs[0],xy.inputs[0])
    height = tree.nodes.new("ShaderNodeVectorMath")
    height.operation = "DOT_PRODUCT"
    height.inputs[1].default_value = (0.,0.,11.)
    tree.links.new(geometry.outputs["Position"],height.inputs[0])
    packed = tree.nodes.new("ShaderNodeCombineXYZ")
    for channel in range(2):
        tree.links.new(xy.outputs[channel],packed.inputs[channel])
    tree.links.new(height.outputs["Value"],packed.inputs[2])
    emission = tree.nodes.new("ShaderNodeEmission")
    tree.links.new(packed.outputs[0],emission.inputs[0])
    tree.links.new(emission.outputs[0],tree.nodes.get("Material Output").inputs["Surface"])


def bake(file, pixels, samples, relief=False):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    noise.seed_set(1492)
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = False
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 3
    scene.render.resolution_percentage = 100
    scene.render.resolution_x = scene.render.resolution_y = pixels
    scene.render.threads_mode = 'FIXED'
    scene.render.threads = 4
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGB'
    scene.render.filepath = str(file)
    scene.view_settings.view_transform = 'Standard'
    scene.world = bpy.data.worlds.new("Softbox")
    scene.world.color = (.77,.82,.89)
    bpy.ops.object.camera_add(location=(0,0,3))
    scene.camera = bpy.context.object
    scene.camera.data.type = 'ORTHO'
    scene.camera.data.ortho_scale = size
    bpy.ops.object.light_add(type='SUN',rotation=(-.89,-.26,0))
    sun = bpy.context.object.data
    sun.angle = .61
    sun.energy = 1.6
    sun.color = (1.,.925,.81)
    bpy.ops.mesh.primitive_plane_add(size=size*1.6)
    mortar = bpy.data.materials.new('Lime')
    mortar.use_nodes = True
    mortar.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value = (.122,.109,.094,1.)
    bpy.context.object.data.materials.append(mortar)
    courses = [rand(.253,.485) for _ in range(13)]
    y = -size/2
    for h in courses:
        height = h*size/sum(courses)
        x = -size/2+rand(.0,.65)
        widths = [rand(.36,.96) for _ in range(rng.randint(6,9))]
        for w in widths:
            width = w*size/sum(widths)
            build(x+width*.5,y+height*.5,width-.008,height-.007)
            x += width
        y += height
    mesh = bpy.data.meshes.new('Limestone')
    mesh.from_pydata(verts,[],faces)
    attr = mesh.color_attributes.new(name='Stone',type='FLOAT_COLOR',domain='POINT')
    attr.data.foreach_set('color',np.asarray(colors,dtype=np.float32).ravel())
    mat = bpy.data.materials.new('Ashlar')
    mat.use_nodes = True
    tree = mat.node_tree
    shader = tree.nodes.get("Principled BSDF")
    dye = tree.nodes.new('ShaderNodeAttribute')
    dye.attribute_name = 'Stone'
    tree.links.new(dye.outputs['Color'],shader.inputs['Base Color'])
    shader.inputs['Roughness'].default_value = .87
    texture = tree.nodes.new('ShaderNodeTexNoise')
    texture.inputs['Scale'].default_value = 382.
    texture.inputs['Detail'].default_value = 4.
    bump = tree.nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = .7
    bump.inputs['Distance'].default_value = .006
    tree.links.new(texture.outputs['Fac'],bump.inputs['Height'])
    tree.links.new(bump.outputs['Normal'],shader.inputs['Normal'])
    mesh.materials.append(mat)
    scene.collection.objects.link(bpy.data.objects.new("Ashlar",mesh))
    print(len(faces),"faces",flush=True)
    if relief:
        scene.view_settings.view_transform = "Raw"
        scene.render.dither_intensity = 0
        encode_relief(mat,bump.outputs["Normal"])
        encode_relief(mortar)
    bpy.ops.render.render(write_still=True)


if __name__=='__main__':
    args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    output = Path(args[0]).resolve() if args else Path(__file__).parent/'surfaces'/'ashlar.png'
    bake(output,int(args[1]) if len(args)>1 else 2048,int(args[2]) if len(args)>2 else 384,args[3:]==["relief"])
