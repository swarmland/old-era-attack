extends RefCounted
const A=preload("res://sim/arcana.gd")
const Roster=preload("res://sim/roster.gd")
var peaks={}
var fragments:ArrayMesh
var crowns=[]
var spheres={}
var firelights=PackedVector3Array()

# One summit-local acceleration structure serves both teams. It contains
# only the raised fragments, with the vertex deformation from summit.gdshader.
var support_mesh:TriangleMesh
var show_fragments=false
# The same local mesh supports both summits. Use exact coordinates to
# reuse stationary contact queries without snapping moving feet to a grid.
var support_cache={}
const SUPPORT_LIMIT=2048

func index_fragments():
 support_cache.clear()
 var faces=fragments.get_faces()
 var seen={}
 for i in faces.size():
  var point=faces[i]
  var d=Vector2(point.x,point.z)
  if not seen.has(d): seen[d]=A.surface_height(d)
  point.y+=seen[d]
  faces[i]=point
 support_mesh=TriangleMesh.new()
 support_mesh.create_from_faces(faces)

# Movement, camera and picking use the continuous hill. Only close-up
# stance and footprints need the topmost stone below the foot.
# Camera updates can run between spell expiry and the next visibility
# rebuild. Skip expired dictionary entries in both queries.
func height(p:Vector2) -> float:
 for crown in crowns:
  if not crown.has("summit"): continue
  var d=p-crown.summit.p
  if d.length_squared()<A.RANGE*A.RANGE: return A.surface_height(d)
 return 0.

func support(p:Vector2) -> float:
 if not show_fragments: return height(p)
 for crown in crowns:
  if not crown.has("summit"): continue
  var d=p-crown.summit.p
  if d.length_squared()>=A.RANGE*A.RANGE: continue
  if support_cache.has(d): return support_cache[d]
  var floor_y=A.surface_height(d)
  var ground=Vector3(d.x,floor_y,d.y)
  var hit=support_mesh.intersect_segment(ground+Vector3.UP,ground)
  var level=floor_y if hit.is_empty() else hit.position.y
  if support_cache.size()>=SUPPORT_LIMIT: support_cache.clear()
  support_cache[d]=level
  return level
 return 0.

func ground(origin,ray):
 var t=origin.y/maxf(.001,-ray.y)
 if crowns:
  var low=maxf(0.,(origin.y-A.HEIGHT)/maxf(.001,-ray.y))
  for j in 32:
   var high=lerpf(low,t,(j+1)/32.)
   var pos=origin+ray*high
   if pos.y>height(Vector2(pos.x,pos.z)): continue
   var bottom=lerpf(low,t,j/32.)
   for i in 8:
    var midpoint=(bottom+high)*.5
    var sample=origin+ray*midpoint
    if sample.y>height(Vector2(sample.x,sample.z)): bottom=midpoint
    else: high=midpoint
   t=high
   break
 var point=origin+ray*t
 return Vector2(point.x,point.z)

# Both passes share the meadow and rock maps, even if a peak was first
# raised with low resolution maps and quality changes during its lifetime.
func bind_ground(world,mat):
 world.Surfaces.bind_maps(mat,["cliff"])
 world.Surfaces.bind(mat,"shingle","res://art/surfaces/shingle.png")
 world.Surfaces.bind(mat,"ledge","res://art/surfaces/ledge.png")
 refresh_ground(world,mat)

func refresh_ground(world,mat):
 for key in ["turf_diff","soil_diff","pavers_diff","pavers_nor_gl","soil_nor_gl","turf_nor_gl","sward","city_offset","trails","noise_map","watershed"]:
  mat.set_shader_parameter(key,world.meadow.get_shader_parameter(key))

func refresh_peaks(world):
 for node in peaks.values():
  refresh_ground(world,node.mesh.material)
  if fragments: refresh_ground(world,node.get_child(0).material_override)

func terrain(world,sim,units,team):
 crowns.clear()
 var ledge
 show_fragments=fragments!=null and world.detail>=2
 for side in 2:
  var crown=sim.crowns[side]
  var peak=crown.get("summit")
  if not peak or team<0 or (side!=team and not world.sight.overlaps(peak.p,A.RANGE)):
   if peaks.has(side): peaks[side].visible=false
   continue
  crowns.append(crown)
  if not peaks.has(side):
   var plane=PlaneMesh.new()
   plane.size=Vector2.ONE*A.RANGE*2.
   plane.subdivide_width=88
   plane.subdivide_depth=88
   var mat=ShaderMaterial.new()
   mat.shader=preload("res://render/shaders/summit.gdshader")
   bind_ground(world,mat)
   mat.set_shader_parameter("radius",A.RANGE)
   mat.set_shader_parameter("height",A.HEIGHT)
   plane.material=mat
   peaks[side]=world.mesh_node(plane,Vector3.ZERO)
   peaks[side].extra_cull_margin=A.HEIGHT
   if fragments:
    var chips=world.mesh_node(fragments,Vector3.ZERO,peaks[side])
    chips.extra_cull_margin=A.HEIGHT
    chips.material_override=mat.duplicate()
    bind_ground(world,chips.material_override)
    chips.material_override.set_shader_parameter("fragmented",true)
  var node=peaks[side]
  node.position=Vector3(peak.p.x,0,peak.p.y)
  node.visible=true
  ledge=node.mesh.material.get_shader_parameter("ledge")
  node.mesh.material.set_shader_parameter("has_ledges",show_fragments)
  var tunnels=PackedVector2Array()
  for b in units:
   if b.k!="siege" or b.hp<=0 or (b.t!=team and not world.in_sight(b.p)): continue
   if b.p.distance_to(peak.p)<A.RANGE+2.: tunnels.append(b.p-peak.p)
   if tunnels.size()==16: break
  var count=tunnels.size()
  node.mesh.material.set_shader_parameter("count",count)
  tunnels.resize(16)
  node.mesh.material.set_shader_parameter("passages",tunnels)
  if fragments:
   var chips=node.get_child(0)
   chips.visible=show_fragments
   chips.material_override.set_shader_parameter("count",count)
   chips.material_override.set_shader_parameter("passages",tunnels)

 var grass=world.pasture.paint
 grass.set_shader_parameter("summit_count",crowns.size())
 if not crowns.is_empty():
  # Use the same live map after quality changes and disable both
  # receiving surfaces when there are no raised fragments.
  for receiver in [grass,world.formation.contact_material]:
   receiver.set_shader_parameter("ledge",ledge)
   receiver.set_shader_parameter("has_ledges",show_fragments)
  var a=crowns.front().summit.p
  var b=crowns.back().summit.p
  grass.set_shader_parameter("summits",Vector4(a.x,a.y,b.x,b.y))

func sphere(world,key,p,r,col):
 if not spheres.has(key):
  var mesh=SphereMesh.new()
  mesh.radial_segments=24
  mesh.rings=12
  mesh.radius=1.
  mesh.height=2.
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://render/shaders/arcana_glow.gdshader")
  mat.set_shader_parameter("kind",key/2)
  mat.set_shader_parameter("hue",col)
  if key>=4: mat.set_shader_parameter("noise_map",world.meadow.get_shader_parameter("noise_map"))
  mesh.material=mat
  spheres[key]=world.mesh_node(mesh,p)
  spheres[key].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var node=spheres[key]
 node.visible=true
 node.position=p
 node.scale=Vector3.ONE*r

func magic(world,sim,team):
 firelights.clear()
 for obj in spheres.values(): obj.visible=false
 if team<0: return
 for side in 2:
  var mage=sim.u[Roster.slot(side,Roster.WIZARD)]
  if mage.hp<=0 or not A.human(mage) or (side!=team and not world.sight.detects(mage)): continue
  if mage.get("arcane_end",0.)>sim.clock:
   sphere(world,side,world.pos(mage.p,1.35),1.55,Color("45afff46"))
  var spell=mage.get("spell",{})
  if mage.has("drain"):
   sphere(world,2+side,world.pos(mage.drain.p,3.1+.18*sin(sim.clock*4.)),.33,Color("ac82ffe8"))
  elif spell.has("charge") or A.orb_ready(mage,sim.clock):
   var point=spell.q if spell.has("charge") else mage.p
   if side!=team and not world.in_sight(point): continue
   var charge=spell.get("charge",mage.get("orb",0.))
   sphere(world,2+side,world.pos(point,3.1+.18*sin(sim.clock*4.)),.33+.45*charge/A.ORB_LIMIT,Color("ac82ffe8"))
 for strike in sim.strikes:
  var side
  var start
  if strike.has("fire_from"):
   side=strike.side
   start=strike.fire_from
  elif strike.get("school",-1)==0:
   var caster=sim.u[strike.source]
   if caster.t!=team and not world.sight.detects(caster): continue
   side=caster.t
   start=caster.p
  else: continue
  var t=clampf(1.-(strike.ends-sim.clock)/strike.duration,0.,1.)
  # Accelerate the descent on short casts so the hot core clears
  # mounted silhouettes until the last instant. Preserve both endpoints.
  var close=1.-smoothstep(4.,11.,start.distance_to(strike.p))
  t=lerpf(t,t*t,close)
  var pos=world.pos(start,1.7).lerp(world.pos(strike.p,.45),t)
  pos.y+=3.*sin(t*PI)
  # The hot core leads a turbulent wake along the tangent of the arc.
  var tangent=world.pos(strike.p,.45)-world.pos(start,1.7)+Vector3.UP*(3.*PI*cos(t*PI))
  var wake=-tangent.normalized()
  sphere(world,4+side,pos,.39,Color("ff5f15ef"))
  sphere(world,6+side,pos+wake*.27,.66,Color("ffb224ba"))
  for key in [4+side,6+side]:
   spheres[key].mesh.material.set_shader_parameter("wake",wake)
 if world.detail==3:
  for key in [4,5]:
   if not spheres.has(key) or not spheres[key].visible: continue
   var point=spheres[key].position
   if world.in_sight(Vector2(point.x,point.z)): firelights.append(point)

static func dashboard(h,a,sim):
 var peak=sim.crowns[a.t].get("summit")
 var y=h.passive_y(a)
 var charge=a.spell.get("charge",a.get("orb",0.))
 if a.spell.has("charge") or A.orb_ready(a,sim.clock):
  h.frame(18,y,259,40)
  h.keycap(27,y+9,"Q")
  var timer="" if a.spell.has("charge") else "   %ds"%ceili(a.orb_end-sim.clock)
  h.label(68,y+25,"+%d HP   +%d MP"%[charge,charge*.1]+timer,15,Color("aff5da"),h.bold)
  h.bar(26,y+34,236,3,charge/A.ORB_LIMIT,Color("b490ff"))
  y+=44
 if peak:
  h.frame(18,y,259,36)
  h.keycap(27,y+6,"R")
  h.label(68,y+24,"Collapse    %.1fs"%maxf(0.,peak.ends-sim.clock),15,h.GOLD,h.bold)
  y+=40
 if a.get("arcane_end",0.)>sim.clock:
  h.frame(18,y,259,32)
  h.label(32,y+22,"Reflect 40%%    %.1fs"%(a.arcane_end-sim.clock),15,Color("84ddff"),h.bold)
