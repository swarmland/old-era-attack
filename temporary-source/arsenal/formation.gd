extends RefCounted
# Merge the articulated Blender parts at distance. Preserve material and
# limb boundaries during vertex clustering, then animate in one GPU draw.
const TROOPS=["soldier","archer","cavalry","scout"]
var groups={}
var counts={}
var shader=ShaderMaterial.new()

func _init():
 shader.shader=preload("res://formation.gdshader")

func prepare(world,k,data):
 var geometry=[]
 var cells={}
 for face in data[1]:
  var part=int(face[4])
  var tri=[]
  for corner in [1,3,2]:
   var v=data[0][int(face[corner])]
   var p=Vector3(v[0],v[1],v[2])
   var grid=Vector3i((p*14.).round())
   var key=Vector4i(grid.x,grid.y,grid.z,part)
   if not cells.has(key): cells[key]=[p,1]
   else:
    cells[key][0]+=p
    cells[key][1]+=1
   tri.append(cells[key])
  if tri[0]!=tri[1] and tri[1]!=tri[2] and tri[0]!=tri[2]:
   geometry.append([face[0],tri,part])
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 var verts=PackedVector3Array()
 var normals=PackedVector3Array()
 var tags=PackedVector2Array()
 for face in geometry:
  for corner in face[1]: verts.append(corner[0]/float(corner[1]))
  var n=(verts[-1]-verts[-3]).cross(verts[-2]-verts[-3]).normalized()
  for j in 3:
   normals.append(n)
   tags.append(Vector2(face[2],1. if k in ["cavalry","scout"] else 0.))
 arrays[Mesh.ARRAY_VERTEX]=verts
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_TEX_UV]=tags
 for variant in 6:
  var colors=PackedColorArray()
  var palette={"team":world.COLORS[variant%2]}
  for face in geometry:
   var key=face[0]
   if not palette.has(key): palette[key]=Color(world.PALETTES[variant/2].get(key,key))
   for j in 3: colors.append(palette[key])
  arrays[Mesh.ARRAY_COLOR]=colors
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(0,shader)
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.use_colors=true
  batch.use_custom_data=true
  batch.mesh=mesh
  var node=MultiMeshInstance3D.new()
  node.multimesh=batch
  node.visible=false
  world.add_child(node)
  var id=k+str(variant)
  groups[id]=node
  counts[id]=0

func start():
 for id in counts: counts[id]=0

func add(id,actor,unit,delta,dt):
 var m=groups[id].multimesh
 var i=counts[id]
 if m.instance_count==0:
  m.instance_count=160
  # Explicit white keeps instance tint from suppressing vertex colours on OpenGL.
  for slot in m.instance_count: m.set_instance_color(slot,Color.WHITE)
 if i>=m.instance_count: return false
 actor.phase+=minf(delta.length()*2.95,dt*18.)
 actor.pace=lerpf(actor.pace,clampf(delta.length()/maxf(.001,dt)*.35,0.,1.),1.-exp(-13.*dt))
 m.set_instance_transform(i,actor.transform)
 m.set_instance_custom_data(i,Color(fposmod(actor.phase,TAU)/TAU,actor.pace,unit.hit/.13,clampf(unit.wait,0.,1.)))
 counts[id]+=1
 return true

func finish():
 for id in counts:
  var node=groups[id]
  node.visible=counts[id]>0
  if node.visible: node.multimesh.visible_instance_count=counts[id]
