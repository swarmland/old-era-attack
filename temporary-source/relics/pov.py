import numpy as np, math
from mathutils import Euler,Matrix
code=open('.tmp/relics/render.py').read().split(' s.render.filepath')[0].replace("('tide-staff',(.25,-1,.09))","")
exec(code+"""
 i=0 if name=='arc-carbine' else 2
 hand=np.fromfile('.tmp/relics/hand%d.bin'%i,dtype='f').reshape(-1,7)
 mesh=bpy.data.meshes.new('glove')
 mesh.from_pydata(hand[:,:3].tolist(),[],np.arange(len(hand)).reshape(-1,3)[:,::-1].tolist())
 glove=bpy.data.objects.new('hand',mesh)
 s.collection.objects.link(glove)
 mat=bpy.data.materials.new('leather')
 mat.diffuse_color=(.087,.036,.021,1)
 glove.data.materials.append(mat)
 a.data.type='PERSP'
 a.location=(0,0,0)
 a.rotation_euler=(math.pi/2,0,0)
 s.render.resolution_x,s.render.resolution_y=960,540
 s.cycles.samples=3
 for focus in range(2 if i==0 else 1):
  a.data.angle=2*math.atan(math.tan(math.radians(54 if focus else 75)/2)*16/9)
  origin=(.035,-.221,-.957) if focus else ((.322,-.277,-.798) if i==0 else (.29,-.24,-.61))
  model=Matrix.Translation(origin) @ Euler((.078,.024 if focus else .19,-.056),'ZXY').to_matrix().to_4x4()
  basis=Matrix.Rotation(math.pi/2,4,'X')
  glove.matrix_world=basis@model
  ob.matrix_world=basis@model@basis.inverted()
  s.render.filepath=os.path.abspath('.tmp/relics/pov%d.png'%(i+focus))
  bpy.ops.render.render(write_still=True)
""")
