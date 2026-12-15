"""A seamless field of overlapping keratin plates for the great wyrm.

blender -b --factory-startup -P art/bake_carapace.py
Optional arguments after -- are output path, side length and sample count.
"""
import math
import random
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector, noise

rng = random.Random(6357)
rand = rng.uniform
cols, rows = 11, 12
verts, faces, colors = [], [], []


def plate(x, y):
    length = rand(.717,.85)/rows
    width = rand(.51,.625)/cols
    kink = rand(-.29,.29)
    z = rand(.008,.012)
    phase = rand(-20,20)
    age = rand(.73,1.19)
    tone = rand(.85,1.18)
    details = []
    n, m = 24,32
    for j in range(m+1):
        t = j/m
        radius = math.sin(math.pi*(.03+.96*t))**.54*(1.36-.71*t)
        for i in range(n+1):
            s = 2*i/n-1
            a = width*(s*radius+kink*t*t)
            b = length*(1-2*t)
            flake = noise.noise(Vector((a*184,b*41,phase)))
            wear = noise.noise(Vector((a*51,b*13,phase)))
            groove = math.cos(33*s+wear*3+t*9)
            keel = math.exp(-41*(s+.035*wear)**2)
            arch = max(0,1-s*s)**.56
            # The tip rises above the root of the next plate, casting
            # a thin shadow rather than a painted black border.
            height = z*(arch*(1+.48*keel)+1.76*t+.056*wear+.044*flake+.022*groove)
            lip = min(1.,(1-t)*14,(1-abs(s))*9)
            height -= .0035*(1-lip)
            if i in (0,n) or j==m: height -= .008
            hue = .71+.32*t+.17*keel+.079*wear+.061*flake+.024*groove
            r = .235*tone*age+.065*(1-lip)
            g = .156*age+.027*keel
            blue = .126*age/tone
            details.append(((a,b,height),(r*hue,g*hue,blue*hue,1.)))
    for tx in [x,x-1,x+1]:
        if abs(tx)>.64: continue
        for ty in [y,y-1,y+1]:
            if abs(ty)>.65: continue
            start = len(verts)
            for (a,b,h),color in details:
                verts.append((tx+a,ty+b,h))
                colors.append(color)
            for j in range(m):
                for i in range(n):
                    k = start+(n+1)*j+i
                    faces.append((k,k+n+1,k+n+2,k+1))


def bake(target,pixels,samples):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    noise.seed_set(42)
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    scene.cycles.use_adaptive_sampling = False
    scene.cycles.max_bounces = 4
    scene.render.resolution_percentage = 100
    scene.render.resolution_x = scene.render.resolution_y = pixels
    scene.render.threads_mode = 'FIXED'
    scene.render.threads = 4
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGB'
    scene.render.filepath = str(target)
    scene.view_settings.view_transform = 'Standard'
    scene.world = bpy.data.worlds.new("Soft sky")
    scene.world.color = (.62,.71,.82)
    bpy.ops.object.camera_add(location=(0,0,3))
    scene.camera = bpy.context.object
    scene.camera.data.type = 'ORTHO'
    scene.camera.data.ortho_scale = 1.
    bpy.ops.object.light_add(type='SUN',rotation=(-.37,-.74,-.11))
    sun = bpy.context.object.data
    sun.angle = .51
    sun.energy = 2.47
    sun.color = (1.,.888,.74)
    bpy.ops.mesh.primitive_plane_add(size=1.54)
    skin = bpy.data.materials.new("Dermis")
    skin.use_nodes = True
    skin.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value = (.081,.042,.03,1.)
    bpy.context.object.data.materials.append(skin)
    for j in range(rows):
        for i in range(cols):
            a = (i+.5*(j%2)+rand(-.072,.072))/cols
            b = (j+rand(-.076,.076))/rows
            plate(a-.5+.009*math.sin(b*math.tau*2),b-.5+.021*math.sin(a*math.tau*2))
    mesh = bpy.data.meshes.new('Carapace')
    mesh.from_pydata(verts,[],faces)
    mesh.polygons.foreach_set("use_smooth",np.ones(len(faces),dtype=bool))
    attr = mesh.color_attributes.new(name='Keratins',type='FLOAT_COLOR',domain='POINT')
    attr.data.foreach_set('color',np.asarray(colors,dtype=np.float32).ravel())
    mat = bpy.data.materials.new('Horn')
    mat.use_nodes = True
    tree = mat.node_tree
    shader = tree.nodes.get("Principled BSDF")
    dye = tree.nodes.new('ShaderNodeAttribute')
    dye.attribute_name = 'Keratins'
    tree.links.new(dye.outputs['Color'],shader.inputs['Base Color'])
    shader.inputs['Roughness'].default_value = .62
    pattern = tree.nodes.new('ShaderNodeTexNoise')
    pattern.inputs['Scale'].default_value = 250.
    pattern.inputs['Detail'].default_value = 4.
    bump = tree.nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = .34
    bump.inputs['Distance'].default_value = .00078
    tree.links.new(pattern.outputs['Fac'],bump.inputs['Height'])
    tree.links.new(bump.outputs['Normal'],shader.inputs['Normal'])
    mesh.materials.append(mat)
    scene.collection.objects.link(bpy.data.objects.new("Scutes",mesh))
    print(len(mesh.polygons),"faces",flush=True)
    bpy.ops.render.render(write_still=True)


if __name__=='__main__':
    args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    output = Path(args[0]).resolve() if args else Path(__file__).parent/'surfaces'/'carapace.png'
    bake(output,int(args[1]) if len(args)>1 else 2048,int(args[2]) if len(args)>2 else 512)
