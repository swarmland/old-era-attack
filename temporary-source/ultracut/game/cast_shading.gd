extends RefCounted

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
  arrays[Mesh.ARRAY_COLOR]=colors
  shaded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  shaded.surface_set_material(i,source.surface_get_material(i))
 target.mesh=shaded
