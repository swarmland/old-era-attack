extends RefCounted
const Profiles=preload("res://cast_profiles.gd")

# One byte per vertex, in GLB accessor order. Transfer the visibility to the
# skinned mesh once before packing the scene, so all instances share the bake.
static func apply(root,model):
 var path="res://art/champions/"+model+".shade"
 if not FileAccess.file_exists(path): return
 var file=FileAccess.open(path,FileAccess.READ)
 var target=root.find_children("*","MeshInstance3D",true,false)[0]
 var source=target.mesh
 var count=source.get_surface_count()
 if file.get_buffer(4).get_string_from_ascii()!="CFA1" or file.get_32()!=count: return
 for i in count:
  if file.get_32()!=source.surface_get_array_len(i): return
 var shaded=ArrayMesh.new()
 for i in count:
  var arrays=source.surface_get_arrays(i)
  var size=source.surface_get_array_len(i)
  var values=file.get_buffer(size)
  if values.size()!=size: return
  var colors=PackedColorArray()
  colors.resize(size)
  for j in size:
   var openness=values[j]/255.
   colors[j]=Color(openness,openness,openness,1.)
  # Encode the portrait coordinates before skinning. The second UV set
  # follows the head through every pose, with no per-frame bone queries.
  if Profiles.LIVERY.has(model):
   var positions=arrays[Mesh.ARRAY_VERTEX]
   var eyes=Profiles.EYES.get(model,Vector4(0.,0.,1.,0.))
   var coords=PackedVector2Array()
   coords.resize(size)
   for j in size:
    var p=positions[j]
    coords[j]=(Vector2(p.x,p.y)-Vector2(eyes.x,eyes.y))/eyes.z
    colors[j].g=clampf(p.y/2.08,0.,1.)
    colors[j].b=smoothstep(-1.42,-.45,(p.z-eyes.w)/eyes.z)
   arrays[Mesh.ARRAY_TEX_UV2]=coords
  arrays[Mesh.ARRAY_COLOR]=colors
  shaded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  shaded.surface_set_material(i,source.surface_get_material(i))
 target.mesh=shaded
