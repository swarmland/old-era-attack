extends MultiMeshInstance3D

# A sliding square of identical geometry. The shader keys each tuft to the
# world-space cell, so a camera step only replaces the fully faded outer row.
const Isles=preload("res://sim/archipelago.gd")
const Arcana=preload("res://sim/arcana.gd")
const CELL=2.5
const EXTENT=8
const FAR_CELL=6.25
var distant=MultiMeshInstance3D.new()
var paint=ShaderMaterial.new()

func build(paths,noise):
 paint.shader=preload("res://render/shaders/pasture.gdshader")
 paint.set_shader_parameter("radius",Arcana.RANGE)
 paint.set_shader_parameter("height",Arcana.HEIGHT)
 paint.set_shader_parameter("noise_map",noise)
 paint.set_shader_parameter("trails",paths)
 paint.set_shader_parameter("surface",ImageTexture.create_from_image(Isles.surface))
 paint.set_shader_parameter("town",Isles.TOWN)
 var rng=RandomNumberGenerator.new()
 rng.seed=31923
 var blades=SurfaceTool.new()
 blades.begin(Mesh.PRIMITIVE_TRIANGLES)
 blades.set_material(paint)
 blades.set_uv2(Vector2(CELL,0.))
 # Stratify the roots to fill gaps without making a visible grid.
 for i in 100:
  var origin=(Vector2(i%10,floori(i/10.))+Vector2(rng.randf(),rng.randf()))*.25-Vector2.ONE*CELL*.5
  var growth=rng.randf_range(.16,.42)
  var gold=rng.randf()
  for j in 7:
   var axis=Vector2.from_angle(j*2.4+rng.randf_range(-.6,.6))
   var d=Vector3(axis.x,0.,axis.y)
   var w=Vector3(-axis.y,0.,axis.x)*rng.randf_range(.005,.013)
   var height=growth*rng.randf_range(.57,1.21)
   var root=origin+axis*rng.randf_range(.008,.124)
   var lean=rng.randf_range(.23,.95)
   var knee=(Vector3.UP*.63+d*lean*.22)*height
   var tip=(Vector3.UP*(1.-lean*.23)+d*lean)*height
   blades.set_uv(root)
   # Red encodes exposure, green ripeness, blue bend, alpha plant part.
   var tone=Color(rng.randf(),gold,0.,1.)
   ribbon(blades,Vector3.ZERO,w*.76,knee,w*.68,tip,tone,.63)
  if i%5==0:
   var head=Vector3(rng.randf_range(-.14,.14),growth*1.62,.05)
   blades.set_uv(origin)
   var stem=Vector3(.004,0.,.004)
   ribbon(blades,Vector3.ZERO,stem,head*.72,stem*.73,head,Color(.6,gold,0.,.5),.72)
   for k in 6:
    var ray=Vector3(cos(k*2.4),0.,sin(k*2.4))
    var along=.78+.038*k
    var base=head*along
    var ear=ray*.021+Vector3.UP*.052
    var side=ray.cross(Vector3.UP)*.009
    ribbon(blades,base,side*.18,base+ear*.55,side,base+ear,Color(.8,gold,0.,0.),along+.025,along,along+.05)
 blades.index()
 grid(self,blades.commit(),CELL)
 # A second, much sparser layer retains silhouettes past the close grid
 # and across the zoomed-in strategy view. Both layers share masks and wind.
 var stems=SurfaceTool.new()
 stems.begin(Mesh.PRIMITIVE_TRIANGLES)
 stems.set_material(paint)
 stems.set_uv2(Vector2(FAR_CELL,1.))
 for i in 128:
  var root=(Vector2(rng.randf(),rng.randf())-Vector2.ONE*.5)*FAR_CELL
  var gold=rng.randf()
  for j in 4:
   var axis=Vector2.from_angle(rng.randf_range(0.,TAU))
   var side=Vector3(-axis.y,0.,axis.x)*rng.randf_range(.016,.041)
   stems.set_uv(root+axis*.074)
   var tone=Color(rng.randf(),gold,0.)
   stems.set_color(tone)
   stems.add_vertex(-side)
   stems.add_vertex(side)
   tone.b=1.
   stems.set_color(tone)
   stems.add_vertex(Vector3(axis.x*.13,rng.randf_range(.15,.41),axis.y*.13))
 grid(distant,stems.commit(),FAR_CELL)

func grid(node,mesh,spacing):
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.mesh=mesh
 batch.instance_count=(2*EXTENT+1)**2
 var slot=0
 for x in range(-EXTENT,EXTENT+1):
  for z in range(-EXTENT,EXTENT+1):
   batch.set_instance_transform(slot,Transform3D(Basis.IDENTITY,Vector3(x,0,z)*spacing))
   slot+=1
 node.multimesh=batch
 var span=(EXTENT+1)*spacing
 node.custom_aabb=AABB(Vector3(-span,-.2,-span),Vector3(span*2.,1.7+Arcana.HEIGHT,span*2.))
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.visible=false

# Keep each seed attached to its stem as the wind bends the plant.
func ribbon(mesh,root,w,knee,edge,tip,tone,bend,start=0.,end=1.):
 var points=[root-w,root+w,knee+edge,knee-edge,tip]
 var flex=[start,start,bend,bend,end]
 for index in [0,1,2,0,2,3,3,2,4]:
  tone.b=flex[index]
  mesh.set_color(tone)
  mesh.add_vertex(points[index])

# Punch holes only in the grass mask. The map and its walkability stay unchanged.
static func grass_mask(sites):
 var mask=Isles.surface.duplicate()
 for p in sites:
  var center=Vector2i(p)+Isles.HALF
  mask.fill_rect(Rect2i(center-Vector2i(2,2),Vector2i(4,4)),Color.BLACK)
 return mask

var plots=[]
var last_plots=[]

func plot_mask(sites):
 var mask=grass_mask(sites)
 for p in plots:
  var center=Vector2i(p.round())+Isles.HALF
  # Leave space for the trestles, timber and wind-bent seed heads.
  # Clip the corners so neighbouring turf can reach the apron.
  # Reserve 255 for cleared plots. Decorative grasses also read
  # this mask and need to distinguish plots from water (zero).
  for half in [Vector2i(4,3),Vector2i(3,4)]:
   mask.fill_rect(Rect2i(center-half,half*2),Color.WHITE)
 return mask

func update_plots(sites):
 # Build a separate mask only after a visible worksite changes. Never
 # expose hidden enemy foundations or modify the navigation surface.
 if plots!=last_plots:
  var mask=plot_mask(sites)
  paint.get_shader_parameter("surface").update(mask)
  last_plots.assign(plots)
 plots.clear()

func exclude_springs(sites):
 paint.get_shader_parameter("surface").update(grass_mask(sites))
 last_plots.clear()

func follow(cam,level,menu):
 var overhead=cam.projection==Camera3D.PROJECTION_ORTHOGONAL
 var active=level>=2 and not menu
 visible=active and not overhead and cam.position.y<21.
 distant.visible=active and (not overhead or cam.size<37.)
 if not distant.visible: return
 var reach=cam.position.y/maxf(.1,cam.basis.z.y) if overhead else clampf(cam.position.y*1.52,8.,17.)
 var anchor=cam.position-cam.basis.z*reach
 anchor.y=0.
 position=anchor.snapped(Vector3(CELL,1.,CELL))
 distant.position=anchor.snapped(Vector3(FAR_CELL,1.,FAR_CELL))
 paint.set_shader_parameter("center",Vector2(anchor.x,anchor.z))
 paint.set_shader_parameter("map_cover",1.-smoothstep(28.,37.,cam.size) if overhead else 0.)

# A short, shrinking segment of compressed stems follows the local hero.
# Rebase after a recall so it never draws a path across the map.
var heel=Vector2.INF
var pressed=false

func track(actor,dt):
 if not visible or not actor or actor.hp<=0 or actor.get("lift",0.)>.35 or actor.has("carrier"):
  if pressed: paint.set_shader_parameter("trample",false)
  pressed=false
  return
 var p=Vector2(actor.p)
 if not pressed or heel.distance_squared_to(p)>16.: heel=p
 else: heel=heel.lerp(p,1.-exp(-4.2*dt))
 if not pressed: paint.set_shader_parameter("trample",true)
 pressed=true
 paint.set_shader_parameter("footpath",Vector4(p.x,p.y,heel.x,heel.y))
