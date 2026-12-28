extends RefCounted
# The distant batches share two team meshes per troop, baked from the live rig.
const TROOPS=["soldier","archer","cavalry","scout"]
var groups={}
var counts={}
var shader=ShaderMaterial.new()

func _init():
 shader.shader=preload("res://formation.gdshader")

func prepare(world,k):
 var file=FileAccess.open("res://art/champions/"+k+".lod",FileAccess.READ)
 if not file: return # Allow a fresh bake from the full rigs.
 var data=file.get_var()
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=data[0]
 arrays[Mesh.ARRAY_NORMAL]=data[1]
 arrays[Mesh.ARRAY_TEX_UV]=data[2]
 arrays[Mesh.ARRAY_INDEX]=data[4]
 var meshes=[]
 for team in 2:
  var colors=PackedColorArray()
  for c in data[3]:
   var dye=smoothstep(.014,.092,minf(c.g,c.b)-c.r)
   var banner=world.COLORS[team]*clampf(c.v*2.8,.94,1.64)
   var paint=c.lerp(banner,dye)
   colors.append(Color(paint.r,paint.g,paint.b,1.))
  arrays[Mesh.ARRAY_COLOR]=colors
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(0,shader)
  meshes.append(mesh)
 for variant in 6:
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.use_colors=true
  batch.use_custom_data=true
  batch.mesh=meshes[variant%2]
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
 if not groups.has(id): return false
 var m=groups[id].multimesh
 var i=counts[id]
 if m.instance_count==0:
  m.instance_count=160
  # Explicit white keeps instance tint from suppressing vertex colours on OpenGL.
  for slot in m.instance_count: m.set_instance_color(slot,Color.WHITE)
 if i>=m.instance_count: return false
 actor.advance_stride(Vector2(delta.x,delta.z).length()/maxf(.65,actor.scale.y),dt)
 actor.update_action(unit,dt,-1.)
 actor.initialized=true
 actor.previous_yaw=actor.rotation.y
 var swing=.5+.46*actor.strike-.27*actor.windup+.13*actor.follow
 m.set_instance_transform(i,actor.transform)
 m.set_instance_custom_data(i,Color(fposmod(actor.phase,TAU)/TAU,actor.pace,unit.hit/.13,swing))
 counts[id]+=1
 return true

func finish():
 for id in counts:
  var node=groups[id]
  node.visible=counts[id]>0
  if node.visible: node.multimesh.visible_instance_count=counts[id]
