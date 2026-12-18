extends RefCounted
const Clash=preload("res://sim/clash.gd")
const Dragon=preload("res://sim/dragon.gd")
const Roster=preload("res://sim/roster.gd")
const Wizard=preload("res://sim/wizard.gd")
const Rescue=preload("res://sim/resurrection.gd")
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
const SCARS=[0,0,8,16]
var tracks=preload("res://render/tracks.gd").new()
var prints=[]
var slots=[]
var print_clock=0.
var next_expiry=INF
const REACTIONS=[0,6,12,16]
var reactions=[]
var nearby_blasts=[]
var sparks:MultiMesh
var shavings=[]
var work_dust:MultiMesh
var prints_mesh:MultiMesh
const PRINT_LIMIT=[0,0,72,156]
var scars=[]
var terrain_count=0
var terrain_burns=PackedVector4Array()
var terrain_heat=Vector4.ZERO
var bowls=Vector4.ZERO
const CHAR_SECONDS=24.

func shade_terrain(world):
 # Bound the work per terrain pixel. Older strikes keep their particles.
 if scars.is_empty() and terrain_count==0: return
 terrain_count=mini(scars.size(),4)
 terrain_burns.resize(4)
 bowls=Vector4.ZERO
 for i in terrain_count:
  var e=scars[-1-i]
  var p=e.pose.origin
  var radius=e.pose.basis.x.length()
  var intensity=1.-smoothstep(.38,1.,e.time)
  if e.style==Style.FIRE:
   # Spread damage through the ground over the first quarter second.
   radius*=lerpf(.16,1.,smoothstep(.0,.27,e.time/e.rate))
   if e.pose.origin.y<.045 and e.time/e.rate>=.27 and intensity>.56:
    bowls[i]=1.
  # A cold surface stays black long after it stops emitting light.
  terrain_heat[i]=1.-smoothstep(.65,3.8,e.time/e.rate)
  terrain_burns[i]=Vector4(p.x,p.z,1./(radius*radius),-intensity if e.style==Style.FROST else intensity)
 world.meadow.set_shader_parameter("bowls",bowls)
 world.meadow.set_shader_parameter("burn_heat",terrain_heat)
 for paint in world.cover_materials:
  paint.set_shader_parameter("burn_count",terrain_count)
  if terrain_count>0: paint.set_shader_parameter("burns",terrain_burns)

var clods:MultiMesh
var ground_marks:MultiMesh
var smoke:MultiMesh
var stacks=0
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

func cards(count,shader,noise,landings=[]):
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
 # Append only the outer fragments. The recessed floor already
 # shades the inner ones. Each contact uses its parent chip's pivot.
 for landing in landings:
  var timing=landing[1]
  for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ONE,Vector2.RIGHT,Vector2.ZERO]:
   s.set_uv(uv)
   s.set_uv2(timing+Vector2(count,0.))
   s.add_vertex(landing[0])
 return s.commit()

func batch(world,mesh,count):
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.use_custom_data=true
 m.mesh=mesh
 m.instance_count=count
 m.visible_instance_count=0
 var half=preload("res://sim/archipelago.gd").EXTENT*.5+Vector2.ONE*16.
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
 # Draw visible bursts after the map-wide translucent visibility plane.
 # Its origin cannot sort correctly against individual pooled bursts.
 for n in CARDS:
  var burst=cards(n,preload("res://render/shaders/pulse.gdshader"),noise)
  burst.surface_get_material(0).render_priority=1
  variant.append(burst)
 for n in SPRAY: water.append(cards(n,preload("res://render/shaders/wake.gdshader"),null))
 var Lingering=preload("res://render/shaders/lingering.gdshader")
 var wisps=cards(5,Lingering,noise)
 var landings=[]
 clods=batch(world,preload("res://render/ejecta.gd").build(noise,landings),SCARS.back())
 ground_marks=batch(world,cards(37,Lingering,noise,landings),SCARS.back())
 tracks.setup(world)
 sparks=batch(world,cards(14,preload("res://render/shaders/reaction.gdshader"),noise),REACTIONS.back())
 # Composite contact glints after the broad translucent spell plume.
 # The normal depth test still hides contacts behind opaque geometry.
 sparks.mesh.surface_get_material(0).render_priority=2
 work_dust=batch(world,cards(15,preload("res://render/shaders/carpentry.gdshader"),noise),12)
 prints_mesh=batch(world,cards(3,preload("res://render/shaders/footprints.gdshader"),noise),PRINT_LIMIT.back())
 smoke=batch(world,wisps,24)
 cloud=batch(world,variant.back(),BURSTS.back())
 plumes=batch(world,cards(16,preload("res://render/shaders/plume.gdshader"),noise),3)
 lines=batch(world,cards(1,preload("res://render/shaders/tracer.gdshader"),noise),TRAILS.back())
 spray=batch(world,water.back(),WAKES.back())

func start_smoke():
 stacks=0

func chimney(at,size,seed,kind,opacity):
 if stacks>=smoke.instance_count: return
 smoke.set_instance_transform(stacks,Transform3D(Basis.from_scale(Vector3.ONE*size),at))
 smoke.set_instance_custom_data(stacks,Color(0.,seed,kind,opacity))
 stacks+=1

func building_smoke(node,b):
 var seed=fposmod(b.id*.618034,1.)
 # Local offsets match the two pots defined by Architecture.hall().
 if b.k=="armory":
  for z in [-.225,.225]:
   chimney(node.transform*Vector3(-1.,5.47,z),.73,seed+z,6,.42)
 var damage=1.-smoothstep(.09,.62,b.hp/maxf(b.cap,1.))
 if damage<=.01: return
 var bounds=node.mesh.get_aabb()
 var top=bounds.get_center()+Vector3.UP*bounds.size.y*.16
 chimney(node.transform*top,1.38,seed,7,damage*.93)

func scorch(world,at,radius,style):
 if style not in [Style.FIRE,Style.FROST,Style.STORM] or radius<1.: return
 if world.Isles.region(at)<0 or preload("res://sim/vale.gd").submerged(at): return
 var center=world.pos(at,.042)
 var size=clampf(radius*1.07,.8,4.2)
 # The central impact moves soil. Peripheral heat can reach farther
 # without raising a wall of dirt beneath the whole formation.
 if style==Style.FIRE: size=minf(size,2.75)
 var life=CHAR_SECONDS if style==Style.FIRE else 4.8
 for mark in scars:
  if mark.pose.origin.distance_squared_to(center)<.68:
   scars.erase(mark)
   scars.append(mark)
   mark.erase("pressed")
   mark.tint=Color.WHITE
   mark.rate=1./life
   mark.time=0.
   mark.style=style
   mark.pose.basis=Basis.from_scale(Vector3.ONE*size)
   return
 emit(scars,Transform3D(Basis.from_scale(Vector3.ONE*size),center),Color.WHITE,style,life)

func emit(pool,pose,tint,style,lifetime):
 serial+=1
 pool.append({style=style,pose=pose,tint=tint,time=0.,rate=1./lifetime,seed=fmod(serial*.618034,1.)})

# Only the visible endpoint matters. No source position or team is exposed.
func collect_blasts(events,sight):
 nearby_blasts.clear()
 for event in events:
  if event[3]<1.: continue
  if COLORS.get(event[2],Style.RADIANT) not in [Style.FIRE,Style.FROST,Style.STORM]: continue
  if sight.contains(event[1]): nearby_blasts.append(event[1])
  if nearby_blasts.size()==8: break

func reaction(actor,unit,mounted,tier):
 if unit.hp<=0. or actor.previous_hp<=unit.hp: return
 contact_burst(actor,mounted,tier,actor.previous_hp-unit.hp>=unit.cap*.15)
 if actor.melee_hit and REACTIONS[tier]:
  var mark=reactions.back()
  mark.delay=Clash.BEAT
  # Contact is on the incoming side, near the shield boss.
  if unit.k=="soldier":
   mark.style+=4
   if actor.champion_rig and actor.champion_rig.style=="soldier" and actor.impact_depth>.52:
    mark.defender=actor

# Confirmed falls and ordinary hits share the same pool. Falling actors
# can already be absent from the simulation when the frame is drawn.
func contact_burst(actor,mounted,tier,heavy):
 var limit=REACTIONS[tier]
 if not limit: return
 var push=Vector2(-actor.impact_side,-actor.impact_depth).rotated(-actor.rotation.y)
 var pose=Transform3D(Basis(Vector3.UP,atan2(push.x,push.y)),actor.position)
 while reactions.size()>=limit: reactions.pop_front()
 emit(reactions,pose,Color.WHITE,int(mounted)+2*int(heavy),.58)

func hammer(worker):
 if shavings.size()>=work_dust.instance_count or not worker.champion_rig: return
 var prop=worker.champion_rig.equipment[0]
 if not prop.visible: return
 var tip=prop.global_transform*Vector3(0.,.29,.13)
 emit(shavings,Transform3D(Basis.IDENTITY,tip),Color.WHITE,0,.61)

func footfall(at,yaw,mounted,tier,terrain=null):
 if tier<2: return
 while prints.size()>=PRINT_LIMIT[tier]: release_print(0)
 var pose=Transform3D(Basis(Vector3.UP,yaw),at+Vector3.UP*.037)
 var stone=absf(at.x)<88. and absf(at.z)<1.47
 if terrain and terrain.crowns and at.y>.04:
  # Project the tread onto the local rock plane. A horizontal stamp
  # would sink at the toe and hang clear of the slope at the heel.
  var p=Vector2(at.x,at.z)
  var dx=Vector2(.135,0.)
  var dz=Vector2(0.,.135)
  var normal=Vector3(terrain.height(p-dx)-terrain.height(p+dx),.27,terrain.height(p-dz)-terrain.height(p+dz))
  pose.basis=Basis(Quaternion(Vector3.UP,normal.normalized()))*pose.basis
  stone=true
 var style=int(mounted)+(2 if stone else 0)
 if not stone: tracks.stamp(at,mounted,yaw)
 var life=1.15 if stone else 8.4
 serial+=1
 var entry={pose=pose,style=style,slot=slots.size(),start=print_clock,life=life,seed=fmod(serial*.618034,1.)}
 prints.append(entry)
 slots.append(entry)
 upload_print(entry)
 next_expiry=minf(next_expiry,print_clock+life)

# Keep creation order for eviction, with a separate packed draw order.
# A removal moves only the last instance. Unchanged prints age on the GPU.
func upload_print(e):
 prints_mesh.set_instance_transform(e.slot,e.pose)
 prints_mesh.set_instance_custom_data(e.slot,Color(fmod(e.start,32.),e.seed,e.style,1./e.life))

func release_print(index):
 var slot=prints[index].slot
 prints.remove_at(index)
 var last=slots.pop_back()
 if slot<slots.size():
  slots[slot]=last
  last.slot=slot
  upload_print(last)

func update_prints(limit,dt):
 if limit==0:
  prints.clear()
  slots.clear()
 while prints.size()>limit: release_print(0)
 print_clock+=dt
 if print_clock>=next_expiry:
  next_expiry=INF
  for i in range(prints.size()-1,-1,-1):
   var death=prints[i].start+prints[i].life
   if print_clock>=death: release_print(i)
   else: next_expiry=minf(next_expiry,death)
 if prints_mesh.visible_instance_count!=slots.size(): prints_mesh.visible_instance_count=slots.size()
 if slots.is_empty():
  print_clock=0.
  next_expiry=INF
 else:
  prints_mesh.mesh.surface_get_material(0).set_shader_parameter("print_clock",fmod(print_clock,32.))

func splash(at,tier):
 if wakes.size()>=WAKES[tier]: wakes.pop_front()
 emit(wakes,Transform3D(Basis.IDENTITY,at+Vector3.UP*.028),Color.WHITE,0,.72)

func animate(pool,batch_mesh,limit,dt):
 while pool.size()>limit: pool.pop_front()
 for i in range(pool.size()-1,-1,-1):
  if batch_mesh==sparks and pool[i].has("delay"):
   pool[i].time=-pool[i].delay*pool[i].rate
   pool[i].erase("delay")
  else: pool[i].time+=dt*pool[i].rate
  if batch_mesh==sparks and pool[i].time>=0. and pool[i].has("defender"):
   # Sample the boss once after posing, then let the sparks fly free.
   # Retain the original ground origin for dust and for unseen units.
   var mark=pool[i]
   var defender=mark.defender
   mark.erase("defender")
   if is_instance_valid(defender) and defender.is_visible_in_tree() and defender.champion_rig.equipment.size()>1:
    var shield=defender.champion_rig.equipment[1]
    var boss=shield.global_transform*shield.mesh.get_aabb().get_center()
    var delta=boss-mark.pose.origin
    if delta.length_squared()<9.:
     mark.tint=Color(.5+delta.x/6.,.5+delta.y/6.,.5+delta.z/6.,0.)
  if pool[i].time>=1.: pool.remove_at(i)
 batch_mesh.visible_instance_count=pool.size()
 for i in pool.size():
  var e=pool[i]
  batch_mesh.set_instance_transform(i,e.pose)
  batch_mesh.set_instance_color(i,e.tint)
  batch_mesh.set_instance_custom_data(i,Color(e.time,e.seed,e.style,e.time/e.rate if batch_mesh==ground_marks else 1.))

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

func illuminate(tier,mouth,heat,firelights,overhead=false):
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
   light.position=center-Vector3.UP*.27
   light.light_color=e.tint
   light.omni_range=clampf(e.pose.basis.x.length()*1.7,3.,8.)
   light.light_energy=4.2*pow(1.-e.time/.76,1.65)
   if e.style==Style.FIRE:
    var radius=e.pose.basis.x.length()
    # From command height a burst can be only a few pixels wide.
    # Lift its light above the crowd. Keep the close flash local so
    # its scattering does not wash out trees beyond the strike.
    var lift=minf(radius*.115,.56) if overhead else .08
    light.position.y+=.32+lift+.68*e.time
    light.light_color=Color("ff912f").lerp(Color("ff4816"),e.time)
    light.omni_range=clampf(radius*1.62,3.3,7.6)
    # Brief reflected flash before the slower orange tail.
    var flash=1.-smoothstep(.04,.21,e.time)
    var bounce=minf(3.55,radius*1.25) if overhead else 1.82
    light.light_energy=(6.2+bounce)*pow(1.-e.time/.76,1.42)+(3. if overhead else 2.1)*flash
   light.visible=true
   count+=1
   if count==lights.size(): break
  # In-flight light uses only slots left by actual impacts.
  for point in firelights:
   if count==lights.size(): break
   var light=lights[count]
   light.position=point
   light.light_color=Color("ff923a")
   light.omni_range=4.6
   light.light_energy=2.8
   light.visible=true
   count+=1
 for i in range(count,lights.size()): lights[i].visible=false

# Encode a persistent compression footprint per bank. Both endpoints
# of the horse axis come from the same frame as the contact shadow.
func press_bank(mark,mounts):
 if not mounts or mark.tint.a>=.999 and mark.has("pressed"): return
 var size=mark.pose.basis.x.length()
 for pair in mounts:
  var center=(pair[0]+pair[1])*.5-mark.pose.origin
  var weight=pair[2]
  if absf(center.y)>1.1 or center.length_squared()>pow(size*.86+1.4,2.): continue
  if mark.has("pressed") and mark.tint.a>=weight: continue
  var axis=pair[1]-pair[0]
  mark.tint=Color(.5+center.x*.1,.5+center.z*.1,atan2(axis.z,axis.x)/TAU+.5,weight)
  mark.pressed=true

func reset(world):
 serial=0
 start_smoke()
 world.arcana.firelights.clear()
 tracks.elapsed=0.
 # Flush both the history and the instance counts on the same frame.
 render(world,[],0.,true,world.detail)

func render(world,events,dt,menu,tier):
 if menu:
  trails.clear()
  bursts.clear()
  wakes.clear()
  scars.clear()
  reactions.clear()
  shavings.clear()
 elif not events.is_empty():
  var shots=0
  var blasts=0
  for e in events:
   if blasts>=BURSTS[tier] and shots>=TRAILS[tier]: break
   if e[3]==Clash.CONTACT: continue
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
    if tier>=2: scorch(world,e[1],radius,style)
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
 smoke.visible_instance_count=stacks if tier>=2 and not menu else 0
 animate(reactions,sparks,REACTIONS[tier],dt)
 animate(shavings,work_dust,12 if tier>=2 else 0,dt)
 update_prints(0 if menu else PRINT_LIMIT[tier],dt)
 if menu or tier<2: tracks.stamps.clear()
 tracks.update(world,dt)
 animate(scars,ground_marks,SCARS[tier],dt)
 shade_terrain(world)
 var settled=0
 for index in scars.size():
  var e=scars[index]
  if e.style!=Style.FIRE: continue
  clods.set_instance_transform(settled,e.pose)
  press_bank(e,world.formation.fallen_mounts)
  clods.set_instance_color(settled,e.tint if e.has("pressed") else Color(0.,0.,0.,0.))
  var slot=scars.size()-1-index
  var bowl=bowls[slot] if slot<terrain_count else 0.
  clods.set_instance_custom_data(settled,Color(e.time,e.seed,bowl,e.time/e.rate))
  settled+=1
 clods.visible_instance_count=settled
 animate(bursts,cloud,BURSTS[tier],dt)
 var heat=follow_breath(world.dragon_mouth,tier,dt)
 animate(trails,lines,TRAILS[tier],dt)
 animate(wakes,spray,WAKES[tier],dt)
 illuminate(tier,world.dragon_mouth,heat,world.arcana.firelights,world.cam.projection==Camera3D.PROJECTION_ORTHOGONAL)
 scatter(world)
 # The cooling bed lights nearby armour and smoke without directing
 # future hit flashes or displacing projectile and impact lights.
 if tier==3 and world.cam.projection==Camera3D.PROJECTION_PERSPECTIVE:
  ember_bounce(world.cam.position)
 events.clear()

func ember_bounce(eye:Vector3):
 if terrain_count==0 or lights.back().visible: return
 for i in terrain_count:
  var e=scars[-1-i]
  if e.style!=Style.FIRE or terrain_heat[i]<=.02: continue
  var at=e.pose.origin
  var distance_sq=eye.distance_squared_to(at)
  if distance_sq>=400.: continue
  var age=e.time/e.rate
  if age<.56: continue
  var brightness=smoothstep(.56,.84,age)*terrain_heat[i]*(1.-smoothstep(196.,400.,distance_sq))
  var light=lights.back()
  light.position=at+Vector3.UP*.52
  light.light_color=Color("ff702c")
  light.omni_range=clampf(e.pose.basis.x.length()*1.16,1.25,3.1)
  light.light_energy=brightness*(1.28+.12*sin(age*13.+e.seed*TAU))
  light.visible=true
  return

# One scattering volume, driven by the strongest nearby light. Use the
# existing depth pass so walls between the camera and the light occlude it.
func scatter(world):
 var post=world.daylight.mesh.material
 var best=0.
 var chosen
 for light in lights:
  if not light.visible: continue
  var weight=light.light_energy/(9.+world.cam.position.distance_squared_to(light.position))
  if weight>best:
   best=weight
   chosen=light
 if not chosen:
  world.flash.set_shader_parameter("source_point",Vector4.ZERO)
  post.set_shader_parameter("glow",Vector4.ZERO)
  return
 var p=chosen.position
 post.set_shader_parameter("glow",Vector4(p.x,p.y,p.z,chosen.omni_range*.68))
 var tint=chosen.light_color
 world.flash.set_shader_parameter("source_point",Vector4(p.x,p.y,p.z,chosen.omni_range))
 world.flash.set_shader_parameter("light_tint",Vector3(tint.r,tint.g,tint.b)*minf(.96,chosen.light_energy*.31))
 # Preserve direct light on armour and ground without turning the
 # entire air column white during the first frames of a large blast.
 var scatter_energy=minf(6.9,chosen.light_energy)
 post.set_shader_parameter("glow_color",Vector3(tint.r,tint.g,tint.b)*scatter_energy*.065)
