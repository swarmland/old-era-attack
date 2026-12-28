import bpy, os
from mathutils import Vector
for name,eye in [('arc-carbine',(-1,.33,.19)),('ember-orb',(.3,-1,.18)),('tide-staff',(.25,-1,.09))]:
 bpy.ops.wm.read_factory_settings(use_empty=True)
 s=bpy.context.scene
 s.render.engine='CYCLES'
 s.cycles.samples=6
 s.cycles.use_denoising=True
 s.render.film_transparent=True
 s.world=bpy.data.worlds.new('Ambient')
 s.world.color=(.48,.52,.65)
 bpy.ops.import_scene.gltf(filepath=os.path.abspath('art/armory/'+name+'.glb'))
 ob=next(o for o in s.objects if o.type=='MESH')
 c=ob.matrix_world @ (sum(map(Vector,ob.bound_box),Vector())/8)
 bpy.ops.object.camera_add(location=c+Vector(eye)*4)
 a=s.camera=bpy.context.object
 a.rotation_euler=(-Vector(eye)).to_track_quat('-Z','Y').to_euler()
 a.data.type='ORTHO'
 s.render.resolution_x,s.render.resolution_y=(480,1440) if 'staff' in name else (1440,540)
 bpy.context.view_layer.update()
 pts=[a.matrix_world.inverted() @ ob.matrix_world @ v.co for v in ob.data.vertices]
 a.data.ortho_scale=2.15*max(max(abs(p.x),abs(p.y)*s.render.resolution_x/s.render.resolution_y) for p in pts)*max(1,s.render.resolution_y/s.render.resolution_x)
 for pos,power,col in [((1,-2,3),190,(1,.84,.67)),((-2,0,2),140,(.65,.8,1)),((0,2,1),120,(1,.75,.5))]:
  bpy.ops.object.light_add(type='AREA',location=c+Vector(pos))
  l=bpy.context.object
  l.rotation_euler=(-Vector(pos)).to_track_quat('-Z','Y').to_euler()
  l.data.energy=power;l.data.size=2;l.data.color=col
 s.render.filepath=os.path.abspath('.tmp/relics/'+name+'.png')
 bpy.ops.render.render(write_still=True)
