extends MultiMeshInstance3D

# A sliding square of identical geometry. The shader keys each tuft to the
# world-space cell, so a camera step only replaces the fully faded outer row.
const Isles=preload("res://archipelago.gd")
const CELL=2.5
const EXTENT=8
var paint=ShaderMaterial.new()

func build(paths,noise):
 paint.shader=preload("res://pasture.gdshader")
 paint.set_shader_parameter("noise_map",noise)
 paint.set_shader_parameter("trails",paths)
 paint.set_shader_parameter("surface",ImageTexture.create_from_image(Isles.surface))
 paint.set_shader_parameter("town",Isles.TOWN)
 paint.set_shader_parameter("cell_size",CELL)
 var rng=RandomNumberGenerator.new()
 rng.seed=31923
 var blades=SurfaceTool.new()
 blades.begin(Mesh.PRIMITIVE_TRIANGLES)
 blades.set_material(paint)
 for i in 31:
  var origin=Vector2(rng.randf_range(-1.16,1.16),rng.randf_range(-1.16,1.16))
  var growth=rng.randf_range(.15,.39)
  var gold=rng.randf()
  for j in 6:
   var axis=Vector2.from_angle(rng.randf_range(0,TAU))
   var d=Vector3(axis.x,0.,axis.y)
   var w=Vector3(-axis.y,0.,axis.x)*rng.randf_range(.008,.018)
   var height=growth*rng.randf_range(.56,1.19)
   var root=origin+axis*rng.randf_range(.016,.24)
   var knee=Vector3.UP*height*.64+d*height*.13
   var tip=Vector3.UP*height+d*height*rng.randf_range(.31,.79)
   var shade=rng.randf()
   # UV stores the shared ground anchor, independent of vertex bending.
   blades.set_uv(root)
   for v in [-w,w,knee+w*.58,-w,knee+w*.58,knee-w*.58,knee-w*.58,knee+w*.58,tip]:
    blades.set_color(Color(shade,gold,clampf(v.y/height,0.,1.)))
    blades.add_vertex(v)
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.mesh=blades.commit()
 batch.instance_count=(2*EXTENT+1)**2
 var slot=0
 for x in range(-EXTENT,EXTENT+1):
  for z in range(-EXTENT,EXTENT+1):
   batch.set_instance_transform(slot,Transform3D(Basis.IDENTITY,Vector3(x,0,z)*CELL))
   slot+=1
 multimesh=batch
 var span=(EXTENT+1)*CELL
 custom_aabb=AABB(Vector3(-span,-.2,-span),Vector3(span*2.,1.2,span*2.))
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 visible=false

# Punch holes only in the grass mask. The map and its walkability stay unchanged.
static func grass_mask(sites):
 var mask=Isles.surface.duplicate()
 for p in sites:
  var center=Vector2i(p)+Isles.HALF
  mask.fill_rect(Rect2i(center-Vector2i(2,2),Vector2i(4,4)),Color.BLACK)
 return mask

func exclude_springs(sites):
 paint.get_shader_parameter("surface").update(grass_mask(sites))

func follow(cam,level,menu):
 visible=level>=2 and not menu and cam.projection==Camera3D.PROJECTION_PERSPECTIVE and cam.position.y<21.
 if not visible: return
 var anchor=cam.position-cam.basis.z*clampf(cam.position.y*1.52,4.,17.)
 anchor.y=0.
 position=anchor.snapped(Vector3(CELL,1.,CELL))
 paint.set_shader_parameter("center",Vector2(anchor.x,anchor.z))
