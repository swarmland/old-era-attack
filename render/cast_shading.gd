extends RefCounted
const Profiles=preload("res://render/cast_profiles.gd")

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
  if model=="horse":
   # Protect the saddle and tack in rest coordinates. Encode a broken
   # edge for socks on the two diagonal legs in the spare blue channel.
   var positions=arrays[Mesh.ARRAY_VERTEX]
   for j in size:
    var p=positions[j]
    var tack=smoothstep(.83,1.03,p.y)*(1.-smoothstep(.42,.56,absf(p.z+.094)))
    colors[j].g=1.-tack
    # Rest height follows the skinned limb. Exclude the tail and
    # preserve the baked visibility and diagonal sock masks.
    colors[j].a=clampf(p.y,0.,1.) if absf(p.z)<.98 else 1.
    var edge=(.28 if p.z>0. else .39)+.02*sin(p.x*45.+p.z*36.)
    colors[j].b=1.-smoothstep(edge-.04,edge+.04,p.y) if p.x*p.z>0. and absf(p.z)<.94 and p.y>.105 else 0.
  elif model in ["soldier","archer"]:
   # Encode a planar pattern on the unposed armor. Its stripe and
   # edging follow the skinned helmet and shoulders without a decal.
   var positions=arrays[Mesh.ARRAY_VERTEX]
   for j in size:
    colors[j].g=clampf(positions[j].x+.5,0.,1.)
    colors[j].b=clampf(positions[j].y-1.1,0.,1.)
    # Keep splashed soil attached to the hem and boots through a stride.
    colors[j].a=clampf(positions[j].y,0.,1.)
  elif Profiles.LIVERY.has(model):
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
