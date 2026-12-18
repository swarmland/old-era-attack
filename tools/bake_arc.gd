extends SceneTree
# Run offline after changing arc.gd geometry. Only a byte of ambient
# visibility per vertex is shipped. Flash triangles never cast shadows.
const Arc=preload("res://render/arc.gd")
const SAMPLES=32
const RANGE=.105

func shade(data):
 var vertices=data[Mesh.ARRAY_VERTEX]
 var normals=data[Mesh.ARRAY_NORMAL]
 var uv=data[Mesh.ARRAY_TEX_UV]
 var faces=PackedVector3Array()
 for i in data[Mesh.ARRAY_INDEX]:
  if uv[i].x!=9.: faces.append(vertices[i])
 var tree=TriangleMesh.new()
 tree.create_from_faces(faces)
 var rays=PackedVector3Array()
 for i in SAMPLES:
  var r=sqrt((i+.5)/SAMPLES)
  var d=Vector2.from_angle(i*2.399963)*r
  rays.append(Vector3(d.x,d.y,sqrt(1.-r*r))*RANGE)
 var shades=PackedByteArray()
 for i in vertices.size():
  var n=normals[i]
  var occlusion=0.
  if n.length_squared()>.98 and uv[i].x!=9.:
   var frame=Basis(Quaternion(Vector3.BACK,n.normalized()))
   var origin=vertices[i]+n*.00055
   for v in rays:
    var hit=tree.intersect_segment(origin,origin+frame*v)
    if hit:
     var weight=1.-origin.distance_to(hit.position)/RANGE
     occlusion+=weight*weight
  shades.append(roundi(255.*(1.-occlusion/SAMPLES)))
 return shades

func _initialize():
 var art=Arc.new()
 var output=FileAccess.open(Arc.SHADE,FileAccess.WRITE)
 if not output:
  quit(1)
  return
 for slot in Arc.FPS.NAMES.size():
  var data=art.geometry(slot)
  var light=shade(data)
  print(slot," ",light.size())
  output.store_32(light.size())
  output.store_buffer(light)
 output.close()
 art.halo.free()
 art.free()
 quit()
