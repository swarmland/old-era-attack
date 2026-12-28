extends RefCounted
const A=preload("res://arcana.gd")
const Roster=preload("res://roster.gd")
var peaks={}
var crowns=[]
var spheres={}

func height(p):
 return A.elevation(crowns,p)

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

func terrain(world,sim,units,team):
 crowns.clear()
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
   plane.subdivide_width=54
   plane.subdivide_depth=54
   var mat=ShaderMaterial.new()
   mat.shader=preload("res://summit.gdshader")
   mat.set_shader_parameter("radius",A.RANGE)
   mat.set_shader_parameter("height",A.HEIGHT)
   plane.material=mat
   peaks[side]=world.mesh_node(plane,Vector3.ZERO)
   peaks[side].extra_cull_margin=A.HEIGHT
  var node=peaks[side]
  node.position=Vector3(peak.p.x,0,peak.p.y)
  node.visible=true
  var tunnels=PackedVector2Array()
  for b in units:
   if b.k!="siege" or b.hp<=0 or (b.t!=team and not world.in_sight(b.p)): continue
   if b.p.distance_to(peak.p)<A.RANGE+2.: tunnels.append(b.p-peak.p)
   if tunnels.size()==16: break
  node.mesh.material.set_shader_parameter("count",tunnels.size())
  tunnels.resize(16)
  node.mesh.material.set_shader_parameter("passages",tunnels)

func sphere(world,key,p,r,col):
 if not spheres.has(key):
  var mesh=SphereMesh.new()
  mesh.radial_segments=24
  mesh.rings=12
  mesh.radius=1.
  mesh.height=2.
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://arcana_glow.gdshader")
  mat.set_shader_parameter("kind",key/2)
  mat.set_shader_parameter("hue",col)
  mesh.material=mat
  spheres[key]=world.mesh_node(mesh,p)
  spheres[key].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var node=spheres[key]
 node.visible=true
 node.position=p
 node.scale=Vector3.ONE*r

func magic(world,sim,team):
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
  var pos=world.pos(start,1.7).lerp(world.pos(strike.p,.45),t)
  pos.y+=3.*sin(t*PI)
  sphere(world,4+side,pos,.52,Color("ff5f15ef"))
  sphere(world,6+side,pos,.72,Color("ffb22468"))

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
