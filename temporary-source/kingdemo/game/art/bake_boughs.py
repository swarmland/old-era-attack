"""Orthographic branch cutouts for canopy.gdshader. No external inputs.

blender -b --factory-startup -P art/bake_boughs.py
Optional arguments after -- are a directory, edge length and Cycles sample count.
"""
import random
import sys
from math import cos, pi, sin
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

verts = []
colors = []
faces = []
rng = random.Random(1479)
rand = rng.uniform


def point(p, tone, stem=False):
    verts.append(tuple(p))
    colors.append((tone, tone*(.66 if stem else .99), tone*(.36 if stem else .91), 1.))


def stem(a, b, width):
    axis = (b-a).normalized()
    side = Vector((-axis.y,axis.x,0.)).normalized()
    up = axis.cross(side)
    base = len(verts)
    for j in range(7):
        angle = 2*pi*j/7
        normal = side*cos(angle)+up*sin(angle)
        point(a+width*normal,.161,True)
        point(b+width*.37*normal,.235,True)
        x,y = base+j*2,base+(j+1)%7*2
        faces.append((x,y,y+1,x+1))


def leaf(a, b, radius, pine):
    axis = (b-a).normalized()
    right = Vector((-axis.y,axis.x,0.)).normalized()
    up = axis.cross(right)
    shade = rand(.185,.477)
    twist = rand(-.97,.97)
    curl = rand(-.41,.69)
    bend = radius*rand(-.53,.53)
    length = (b-a).length
    n = 4 if pine else 16
    start = len(verts)
    for i in range(n+1):
        t = i/n
        if pine:
            width = radius*(1.-t**3)*(.76+.36*sin(pi*t))
        else:
            width = radius*(sin(pi*t)**.75)*(.89+.19*cos(pi*t))*(1+.09*(i%2))
        roll = twist*(.69+t*.48)
        across = right*cos(roll)+up*sin(roll)
        ceiling = axis.cross(across)
        center = a+(b-a)*t+length*curl*t*(1.-t)*up+right*bend*t*t
        for j in [-1,0,1]:
            v = center+max(.00003,width)*j*across
            v += ceiling*width*abs(j)*(.31+.12*sin(3*pi*t))
            point(v,shade*(.84+.33*t)*(.83 if j==0 else 1.))
        if i:
            for j in range(2):
                q = start+i*3+j
                faces.append((q-3,q-2,q+1,q))
        if not pine and i and i<n-1:
            # Rib highlights are part of the diffuse bake.
            colors[-2] = (shade*1.27,shade*1.27,shade*1.05,1.)


def generate(pine):
    root = Vector((0.,.501,0.))
    tip = Vector((.004,-.391,.015))
    stem(root,tip,.012)
    n = 34 if pine else 17
    for i in range(n):
        t = (i+.4)/n
        side = 1 if i%2 else -1
        a = root.lerp(tip,t*.92+.038)
        span = rand(.225,.362)*(1.-t**1.7)**.7
        b = a+Vector((side*span,-rand(.092,.21)*(1.-t*.33),rand(-.034,.034)))
        if i==n-1:
            b = tip
        mid = a.lerp(b,.46)+Vector((0.,.026,rand(-.016,.016)))
        stem(a,mid,.007)
        stem(mid,b,.004)
        count = 44 if pine else 10
        for j in range(count):
            f = (j+1)/count
            p = a.lerp(mid,f*2) if f<=.5 else mid.lerp(b,f*2-1.)
            axis = (mid-a if f<.5 else b-mid).normalized()
            normal = Vector((-axis.y,axis.x,0.)).normalized()
            tilt = rand(.44,1.39)*(1 if j%2 else -1)
            direction = (axis*cos(tilt)+normal*sin(tilt)+Vector((0,0,rand(-.64,.64)))).normalized()
            size = rand(.036,.096) if pine else rand(.075,.15)
            if i==n-1: size *= .73
            end = p+direction*size
            end.x = min(.49,max(-.49,end.x))
            end.y = max(end.y,-.462)
            if (end-p).length<.002: continue
            leaf(p,end,rand(.003,.007) if pine else size*rand(.204,.347),pine)


def bake(path, pine, pixels, samples):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    scene.cycles.use_adaptive_sampling = False
    scene.cycles.max_bounces = 4
    scene.render.resolution_percentage = 100
    scene.render.resolution_x = scene.render.resolution_y = pixels
    scene.render.threads_mode = 'FIXED'
    scene.render.threads = 5
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    scene.render.filepath = str(path)
    scene.view_settings.view_transform = 'Standard'
    scene.world = bpy.data.worlds.new("Sky")
    scene.world.color = (.79,.82,.89)
    bpy.ops.object.camera_add(location=(0,0,3))
    scene.camera = bpy.context.object
    scene.camera.data.type = 'ORTHO'
    scene.camera.data.ortho_scale = 1.
    bpy.ops.object.light_add(type='SUN',rotation=(.23,-.41,-.32))
    sun = bpy.context.object.data
    sun.energy = 1.42
    sun.angle = .48
    verts.clear()
    colors.clear()
    faces.clear()
    generate(pine)
    mesh = bpy.data.meshes.new('Bough')
    mesh.from_pydata(verts,[],faces)
    attr = mesh.color_attributes.new(name='Veins',type='FLOAT_COLOR',domain='POINT')
    attr.data.foreach_set('color',np.asarray(colors,dtype=np.float32).ravel())
    mat = bpy.data.materials.new('Laminate')
    mat.use_nodes = True
    tree = mat.node_tree
    diffuse = tree.nodes.get('Principled BSDF')
    pigment = tree.nodes.new('ShaderNodeAttribute')
    pigment.attribute_name = 'Veins'
    tree.links.new(pigment.outputs['Color'],diffuse.inputs['Base Color'])
    diffuse.inputs['Roughness'].default_value = .73
    mesh.materials.append(mat)
    scene.collection.objects.link(bpy.data.objects.new("Foliage",mesh))
    print(path,len(faces),'faces',flush=True)
    bpy.ops.render.render(write_still=True)


if __name__=='__main__':
    args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    folder = Path(args[0]).resolve() if args else Path(__file__).parent/'surfaces'
    for name in ['broadleaf','needles']:
        bake(folder/(name+'.png'),name=='needles',int(args[1]) if len(args)>1 else 1024,
             int(args[2]) if len(args)>2 else 384)
