extends SceneTree
# Offline vertex-colour LOD. Sample the posed skin before clustering, preserving
# the leg boundaries that drive the formation shader's per-instance gait.
var cells={}
var faces=[]

func _initialize(): run.call_deferred()

func run():
 var world=preload("res://render/world.gd").new()
 root.add_child(world)
 for role in world.formation.TROOPS:
  cells.clear()
  faces.clear()
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,role+"0",0)
  var model=actor.champion_rig
  var mounted=model.steed!=null
  collect(model.mesh,model.transform,model.rig,not mounted,false)
  for prop in model.equipment:
   collect(prop,model.transform*prop.transform,null,false,false)
  if mounted: collect(model.steed.body,Transform3D.IDENTITY,null,true,true)
  save(role,mounted)
  actor.queue_free()
 quit()

func collect(node,frame,rig,legs,horse):
 var bones=[]
 var tex
 var gear=not rig and not horse
 if not gear: tex=node.material_override.get_shader_parameter("dye").get_image()
 if rig:
  for j in node.skin.get_bind_count():
   var id=node.skin.get_bind_bone(j)
   if id<0: id=rig.find_bone(node.skin.get_bind_name(j))
   bones.append(rig.get_bone_global_pose(id)*rig.get_bone_global_rest(id).affine_inverse())
 var data=node.mesh.surface_get_arrays(0)
 var refs=[]
 for i in data[Mesh.ARRAY_VERTEX].size():
  var p=data[Mesh.ARRAY_VERTEX][i]
  var rest=p
  if rig:
   var posed=Vector3.ZERO
   for j in 4:
    var k=i*4+j
    posed+=(bones[data[Mesh.ARRAY_BONES][k]]*p)*data[Mesh.ARRAY_WEIGHTS][k]
   p=posed
  p=frame*p
  var part=0
  if legs and p.y<(1.02 if horse else .91):
   part=-1 if p.x<0 else 1
   if horse and p.z<0.: part*=5
  var uv=data[Mesh.ARRAY_TEX_UV][i]
  var tint
  if gear:
   tint=Color("126384") if uv.x<1.5 else (Color("cc934c") if uv.x<2.5 else Color("a2a8b3"))
  else:
   tint=tex.get_pixel(int(fposmod(uv.x,1.)*tex.get_width()),int(fposmod(uv.y,1.)*tex.get_height()))
  # Retain a few faction-colored samples on the crown and upper
  # arms when clustering reduces a helmet to a handful of vertices.
  if rig and ((rest.y>1.93 and absf(rest.x)<.076) or (absf(rest.y-1.61)<.073 and absf(absf(rest.x)-.296)<.078)):
   tint=Color("12719a")
  var q=Vector3i((p*(18. if gear else 13.)).round())
  var key=Vector4i(q.x,q.y,q.z,part+10*int(gear))
  if not cells.has(key): cells[key]=[cells.size(),Vector3.ZERO,Color(0,0,0,0),0,part]
  var cell=cells[key]
  cell[1]+=p
  cell[2]+=tint
  cell[3]+=1
  refs.append(cell[0])
 var indices=data[Mesh.ARRAY_INDEX]
 var unique={}
 for i in range(0,indices.size(),3):
  var a=refs[indices[i]]
  var b=refs[indices[i+1]]
  var c=refs[indices[i+2]]
  if a==b or a==c or b==c: continue
  var key=[a,b,c]
  key.sort()
  if unique.has(key): continue
  unique[key]=true
  faces.append_array([a,b,c])

func save(role,mounted):
 var points=PackedVector3Array()
 var tags=PackedVector2Array()
 var colors=PackedColorArray()
 var normals=PackedVector3Array()
 for cell in cells.values():
  points.append(cell[1]/cell[3])
  colors.append(cell[2]/float(cell[3]))
  tags.append(Vector2(cell[4],float(mounted)))
  normals.append(Vector3.ZERO)
 for i in range(0,faces.size(),3):
  var a=points[faces[i]]
  var normal=(points[faces[i+2]]-a).cross(points[faces[i+1]]-a)
  for j in 3: normals[faces[i+j]]+=normal
 for i in normals.size(): normals[i]=normals[i].normalized()
 print(role," vertices ",points.size()," triangles ",faces.size()/3)
 var file=FileAccess.open("res://art/champions/"+role+".lod",FileAccess.WRITE)
 file.store_var([points,normals,tags,colors,PackedInt32Array(faces)])
