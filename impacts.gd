extends RefCounted
const Dragon=preload("res://dragon.gd")
const Roster=preload("res://roster.gd")
const Wizard=preload("res://wizard.gd")
const Rescue=preload("res://resurrection.gd")
# IDs match pulse.gdshader. Use existing event pigments so online and local
# effects agree without disclosing the caster or sending extra network state.
enum Style { RADIANT, FIRE, FROST, RENEWAL, STORM, FALL }
const BURSTS=[6,12,18,24]
const TRAILS=[12,28,44,64]
const WAKES=[6,12,20,32]
const CARDS=[2,14,28,46]
const SPRAY=[1,6,11,17]
const COLORS={
 Rescue.FALL:Style.FALL,
 Color.ORANGE:Style.FIRE,Dragon.FIRE:Style.FIRE,Color("ff754a"):Style.FIRE,
 Wizard.SHIFT_COLOR[1]:Style.FROST,Color("63edff"):Style.FROST,
 Color.AQUAMARINE:Style.RENEWAL,Rescue.LIGHT:Style.RENEWAL,
 Wizard.SHIFT_COLOR[2]:Style.RENEWAL,Roster.COLORS[1]:Style.RENEWAL,
 Roster.COLORS[3]:Style.STORM,Color("ae7aff"):Style.STORM
}
var bursts=[]
var trails=[]
var wakes=[]
var cloud:MultiMesh
var lines:MultiMesh
var plumes:MultiMesh
var spray:MultiMesh
var variant=[]
var water=[]
var serial=0
var lights=[]

func cards(count,shader,noise):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var mat=ShaderMaterial.new()
 mat.shader=shader
 if noise: mat.set_shader_parameter("noise_map",noise)
 s.set_material(mat)
 for i in count:
  for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ONE,Vector2.RIGHT,Vector2.ZERO]:
   s.set_uv(uv)
   s.set_uv2(Vector2(i,0))
   s.add_vertex(Vector3(uv.x-.5,uv.y-.5,0))
 return s.commit()

func batch(world,mesh,count):
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.use_custom_data=true
 m.mesh=mesh
 m.instance_count=count
 m.visible_instance_count=0
 var half=preload("res://archipelago.gd").EXTENT*.5+Vector2.ONE*16.
 m.custom_aabb=AABB(Vector3(-half.x,-12,-half.y),Vector3(half.x*2,40,half.y*2))
 var node=MultiMeshInstance3D.new()
 node.multimesh=m
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(node)
 return m

func setup(world,noise):
 # Fixed pool, no shadow passes or per-event light allocations.
 for i in 3:
  var light=OmniLight3D.new()
  light.visible=false
  light.shadow_enabled=false
  light.omni_attenuation=1.35
  world.add_child(light)
  lights.append(light)
 for n in CARDS: variant.append(cards(n,preload("res://pulse.gdshader"),noise))
 for n in SPRAY: water.append(cards(n,preload("res://wake.gdshader"),null))
 cloud=batch(world,variant.back(),BURSTS.back())
 plumes=batch(world,cards(16,preload("res://plume.gdshader"),noise),3)
 lines=batch(world,cards(1,preload("res://tracer.gdshader"),noise),TRAILS.back())
 spray=batch(world,water.back(),WAKES.back())

func emit(pool,pose,tint,style,lifetime):
 serial+=1
 pool.append({style=style,pose=pose,tint=tint,time=0.,rate=1./lifetime,seed=fmod(serial*.618034,1.)})

func splash(at,tier):
 if wakes.size()>=WAKES[tier]: wakes.pop_front()
 emit(wakes,Transform3D(Basis.IDENTITY,at+Vector3.UP*.028),Color.WHITE,0,.72)

func animate(pool,batch_mesh,limit,dt):
 while pool.size()>limit: pool.pop_front()
 for i in range(pool.size()-1,-1,-1):
  pool[i].time+=dt*pool[i].rate
  if pool[i].time>=1.: pool.remove_at(i)
 batch_mesh.visible_instance_count=pool.size()
 for i in pool.size():
  var e=pool[i]
  batch_mesh.set_instance_transform(i,e.pose)
  batch_mesh.set_instance_color(i,e.tint)
  batch_mesh.set_instance_custom_data(i,Color(e.time,e.seed,e.style,1))

func trace_pose(start,end):
 var pose=Transform3D.IDENTITY
 var axis=end-start
 var up=Vector3.RIGHT if absf(axis.normalized().y)>.999 else Vector3.UP
 pose.origin=(start+end)*.5
 pose.basis=Basis.looking_at(axis,up).scaled_local(Vector3(1,1,axis.length()))
 return pose

func follow_breath(mouth,tier,dt):
 # Keep the far end on the actual strike point as the jaw moves.
 var heat=0.
 var count=0
 for i in range(trails.size()-1,-1,-1):
  var e=trails[i]
  if e.style!=1: continue
  if mouth==Vector3.ZERO or mouth.distance_squared_to(e.target)<.0025:
   trails.remove_at(i)
   continue
  e.pose=trace_pose(mouth,e.target)
  var age=e.time+dt*e.rate
  if age>=1.: continue
  heat=maxf(heat,1.-smoothstep(.28,.89,age))
  if tier>=2 and count<plumes.instance_count:
   plumes.set_instance_transform(count,e.pose)
   plumes.set_instance_custom_data(count,Color(age,e.seed,0,1))
   count+=1
 plumes.visible_instance_count=count
 return heat

func illuminate(tier,mouth,heat):
 var count=0
 if tier==3 and heat>0.:
  var warm=lights[0]
  warm.position=mouth
  warm.light_color=Color("ff8d39")
  warm.light_energy=2.56*heat
  warm.omni_range=4.35
  warm.visible=true
  count=1
 if tier==3:
  for i in range(bursts.size()-1,-1,-1):
   var e=bursts[i]
   if e.time>.76 or e.style==Style.FALL: continue
   var center=e.pose.origin+Vector3.UP*1.15
   var duplicate=false
   for j in count:
    if lights[j].position.distance_squared_to(center)<4.: duplicate=true
   if duplicate: continue
   var light=lights[count]
   light.position=center
   light.light_color=e.tint
   light.omni_range=clampf(e.pose.basis.x.length()*1.7,3.,8.)
   light.light_energy=3.4*pow(1.-e.time/.76,2.)
   light.visible=true
   count+=1
   if count==lights.size(): break
 for i in range(count,lights.size()): lights[i].visible=false

func render(world,events,dt,menu,tier):
 if menu:
  trails.clear()
  bursts.clear()
  wakes.clear()
 elif not events.is_empty():
  var shots=0
  var blasts=0
  for e in events:
   if blasts>=BURSTS[tier] and shots>=TRAILS[tier]: break
   if e[3]>0 and blasts>=BURSTS[tier]: continue
   if e[3]<=0 and shots>=TRAILS[tier]: continue
   if not world.in_sight(e[1]): continue
   var radius=e[3]
   var pose=Transform3D.IDENTITY
   if radius>0:
    pose.origin=world.pos(e[1],.13)
    pose.basis=Basis.from_scale(Vector3.ONE*radius)
    var style=COLORS.get(e[2],Style.RADIANT)
    var duration=1.32 if style==Style.FALL else (.92 if style==Style.RADIANT else 1.)
    emit(bursts,pose,e[2],style,duration)
    blasts+=1
   else:
    var start=world.pos(e[0],1.24)
    var end=world.pos(e[1],1.24)
    var breath=e[2]==Dragon.FIRE and e[0]==Dragon.DEN
    if breath:
     if world.dragon_mouth==Vector3.ZERO: continue
     start=world.dragon_mouth
     end.y=.36
    if end.distance_squared_to(start)<.0025: continue
    var bolt=e[2]==Wizard.Resonance.BOLT
    emit(trails,trace_pose(start,end),e[2],2 if bolt else int(breath),.29 if bolt else (.42 if breath else .14))
    if breath: trails.back().target=end
    shots+=1
 if cloud.mesh!=variant[tier]: cloud.mesh=variant[tier]
 if spray.mesh!=water[tier]: spray.mesh=water[tier]
 animate(bursts,cloud,BURSTS[tier],dt)
 var heat=follow_breath(world.dragon_mouth,tier,dt)
 animate(trails,lines,TRAILS[tier],dt)
 animate(wakes,spray,WAKES[tier],dt)
 illuminate(tier,world.dragon_mouth,heat)
 events.clear()
