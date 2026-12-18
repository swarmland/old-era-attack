extends Node3D
const Clash=preload("res://sim/clash.gd")
const TROT_LENGTH=2.44
const Champion=preload("res://render/champion.gd")
const ShooterMotion=preload("res://render/shooter_motion.gd")

# All motion is local to the renderer. Keep the root at ground level for
# selection, shadows and the guardian's orbit.
var collapse
var last_site:Vector2
var team=2
var hit_time=1.
var melee_hit=false
var last_hit=0.
var impact_side=0.
var impact_depth=1.
var impact_strength=1.
var impact_yaw=0.
var recovery_step=0.
var buckle=0.
var shock=0.
var catch_delay=0.
var stumble=Vector3.ZERO
var footing=Vector2.ZERO
var sidestep=Vector3.ZERO
var previous_hp=-1.
var previous_cap=0.
var last_loss=0.
var before_hit=-1.
var momentum=Vector3.ZERO
var inertia=Vector3.ZERO
var champion_rig
var ground_shadow:ShaderMaterial
var torso:Node3D
var legs=[]
var arms=[]
var knees=[]
var hind=[]
var feet=[]
var head:Node3D
var rider:Node3D
var landing=0.
var previous_height=0.
var duration=.5
var quick_contact=false
var reverse=false
var recoil=0.
var shooting
var aim_pitch=0.
var windup=0.
var guard_weight=0.
var gesture=0.
var channeling=false
var meditation=0.
var last_cast_end=-1.
var cast_slot=-1
var follow=0.
var strike=0.
var turn=0.
var previous_yaw=0.
var initialized=false
var body:MeshInstance3D
var robe:ShaderMaterial
var phase=0.
var pace=0.
var travel=Vector3.ZERO
var action=0.
var captures=0
var work=0.
var building=false
var burden=0.
var build_time=0.
var previous_wait=0.
var previous_swing=0.
var breath_time=0.
var alert_age=2.
var alert_point=Vector2.ZERO
var glance=0.
var startle=0.
var cooldowns=[]

func pivot_mesh(world,key,parent,anchor,origin):
 var joint=Node3D.new()
 parent.add_child(joint)
 joint.position=anchor-origin
 world.mesh_node(world.kit[key],-anchor,joint)
 return joint

func assemble(world,key,id):
 phase=fposmod(id*2.4,TAU)
 breath_time=id*1.7
 if Champion.supports(key):
  champion_rig=Champion.new()
  add_child(champion_rig)
  if champion_rig.mount(world,self,key,id):
   if champion_rig.role=="shooter": shooting=ShooterMotion.new()
   champion_rig.animate(self,null,0.)
   return
  champion_rig.queue_free()
  champion_rig=null
  if key.left(-1) in Champion.HOUSEHOLD: key="soldier"+key.right(1)
 torso=Node3D.new()
 add_child(torso)
 torso.position.y=.879
 body=world.mesh_node(world.kit[key],Vector3.DOWN*.879,torso)
 # Split coats follow the animated legs. Only full robes conceal the shins.
 var full_robe=key.left(-1) in world.MAGES or key=="tidecaller2"
 if world.kit.has(key+"5"):
  robe=body.mesh.surface_get_material(0).duplicate()
  body.material_override=robe
 if world.kit.has(key+"8"):
  var neck=Vector3(0,1.524,.024) if world.kit.has(key+"5") else Vector3.UP*1.464
  head=pivot_mesh(world,key+"8",torso,neck,torso.position)
 if world.kit.has(key+"9"):
  rider=pivot_mesh(world,key+"9",torso,Vector3(0,1.5,-.06),torso.position)
 for side in [-1,1]:
  var hip=Node3D.new()
  add_child(hip)
  var mounted=world.kit.has(key+str(side*6))
  hip.position=Vector3(0,1.06,.628) if mounted else Vector3.UP*.864
  var thigh=world.mesh_node(world.kit[key+str(side)],-hip.position,hip)
  if mounted:
   var rear=Node3D.new()
   add_child(rear)
   rear.position=Vector3(0,1.06,-.628)
   world.mesh_node(world.kit[key+str(side*6)],-rear.position,rear)
   hind.append(rear)
  if world.kit.has(key+str(side*5)):
   var knee=Node3D.new()
   hip.add_child(knee)
   knee.position=Vector3.UP*(.506-.864)
   var shin=world.mesh_node(world.kit[key+str(side*5)],Vector3.DOWN*.506,knee)
   # A floor-length robe encloses these meshes. Keep all pivots live so
   # foot planting, body motion and ground effects use the same skeleton.
   if full_robe:
    thigh.visible=false
    shin.visible=false
   knees.append(knee)
   var ankle=Vector3(.129*side,.201,-.066*side)
   feet.append(pivot_mesh(world,key+str(side*7),knee,ankle,Vector3.UP*.506))
  legs.append(hip)
  if not world.kit.has(key+str(side*2)): continue
  var shoulder=Node3D.new()
  torso.add_child(shoulder)
  var pivot=Vector3(.239*side,1.37,0)
  shoulder.position=pivot-Vector3.UP*.879
  world.mesh_node(world.kit[key+str(side*2)],-pivot,shoulder)
  arms.append(shoulder)

# Keep the same cycle when a troop changes between its near rig and a batch.
func advance_stride(distance,dt):
 var mounted=rider!=null or not hind.is_empty()
 var speed=distance/maxf(.001,dt)
 pace=lerpf(pace,clampf(speed*(.26 if mounted else .35),0.,1.),1.-exp(-13.*dt))
 var length=TROT_LENGTH if mounted else lerpf(1.55,2.55,smoothstep(.55,.98,pace))
 # The shoe meets the ground just before the loaded part of the
 # diagonal beat. Trigger the print and sound together on touchdown.
 var contact=1.04 if mounted else PI*.5
 var before=floori((phase+contact)/PI)
 var next=phase+minf(TAU*distance/length,dt*18.)
 phase=fposmod(next,TAU)
 return before!=floori((next+contact)/PI) and pace>.28

func pulse(t,start,peak,end):
 return smoothstep(start,peak,t)*(1.-smoothstep(peak,end,t))

func update_action(unit,dt,clock):
 var swing=unit.get("swing_until",0.)
 var basic=unit.wait>previous_wait+.035
 var acting=basic or swing>previous_swing
 if unit.k=="king":
  var count=unit.get("captures",0)
  acting=acting or count>captures
  captures=count
 if unit.k=="villager":
  var loaded=unit.get("cargo",0)>0
  burden=move_toward(burden,float(loaded),dt*4.)
  building=unit.get("directive",{}).get("verb",-1)==preload("res://sim/rts.gd").BUILD
  var busy=building or (unit.get("job",-1)>=0 and unit.wait>0.)
  var hard_at_work=busy and not loaded and pace<.22
  work=move_toward(work,float(hard_at_work),dt*4.)
  build_time=fposmod(build_time+dt*(1.56 if building else 1.),1.)
  if busy or loaded: acting=false
 if unit.has("cd") and not arms.is_empty() and unit.k!="shooter":
  for i in mini(cooldowns.size(),unit.cd.size()):
   if unit.cd[i]>cooldowns[i]+.05: acting=true
  cooldowns.assign(unit.cd)
 previous_wait=unit.wait
 previous_swing=swing
 if initialized and acting:
  quick_contact=unit.k in ["warrior","soldier","cavalry","guard","warden"] and basic
  reverse=not reverse
  match unit.k:
   "wizard": duration=.78
   "king": duration=.88
   "archer","scout": duration=.84
   "shooter": duration=.16
   _: duration=.51
  action=1.
 else: action=maxf(0.,action-dt/duration)
 var t=1.-action
 # The clash mix lands 78 ms after the cue. Compress the approach and
 # hold the contact pose briefly without slowing the actor or simulation.
 if quick_contact:
  var elapsed=t*duration
  if elapsed<Clash.BEAT: t=.46*elapsed/Clash.BEAT
  else: t=.46+.54*smoothstep(.117,duration,elapsed)
 windup=pulse(t,0.,.22,.48)
 strike=pulse(t,.16,.46,.89)
 follow=pulse(t,.37,.62,1.)
 if work>0.:
  windup=lerpf(windup,pulse(build_time,0.,.28,.54),work)
  strike=lerpf(strike,pulse(build_time,.27,.5,.91),work)
  follow=lerpf(follow,pulse(build_time,.48,.68,1.),work)
 if unit.k=="warrior":
  var raised=clock>=0. and unit.get("guard_until",0.)>clock and unit.get("hp",1)>0
  guard_weight=lerpf(guard_weight,float(raised),1.-exp(-18.*dt))
 if unit.k!="wizard": return
 var spell=unit.get("spell",{})
 if spell:
  # Rise into the hold, then breathe through long channels. The torso
  # and wrist use the same clock, even when a remote cast begins mid-way.
  var seconds=spell.get("duration",1.)
  last_cast_end=spell.get("ends",-1.)
  var elapsed=seconds-(last_cast_end-clock) if last_cast_end>=0. and clock>=0. else 0.
  if not channeling: gesture=0.
  channeling=true
  cast_slot=spell.get("slot",-1)
  gesture=maxf(lerpf(gesture,1.,1.-exp(-12.*dt)),smoothstep(.0,.29,elapsed))
  windup=gesture*(.91+.065*sin(4.1*elapsed))
  strike=0.
  follow=0.
 elif channeling:
  # A complete cast launches straight from the held pose. An interrupt
  # lowers the hand without a spurious second windup or attack.
  channeling=false
  var complete=meditation<=0. and last_cast_end>=0. and clock>=last_cast_end-.001
  if complete and unit.get("hp",1)>0:
   duration=.59
   action=.78
   windup=gesture
  else:
   action=0.
   windup=gesture
  strike=0.
  follow=0.
 elif gesture>.001:
  gesture*=exp(-14.*dt)
  if action<=0.: windup=gesture

func fall(id,age):
 if not collapse:
  collapse=preload("res://render/collapse.gd").new(champion_rig,id)
  # An infantryman braced beside a grounded horse cannot take another
  # recovery step. Carry the loss of balance into the fall.
  if not champion_rig.steed and sidestep.length_squared()>.01:
   collapse.off_balance=smoothstep(.1,.74,sidestep.length())
  if has_meta("martial"): get_meta("martial").update(self,{hp=0.},0.)
 collapse.apply(champion_rig,age)
 if ground_shadow: ground_shadow.set_shader_parameter("prone",smoothstep(.12,.82,age))

func recover():
 if collapse:
  champion_rig.transform=Transform3D(Basis.from_scale(collapse.size),Vector3.ZERO)
  collapse=null
  for prop in champion_rig.equipment: prop.visible=true
  initialized=false
  hit_time=1.
  buckle=0.
  shock=0.
  recovery_step=0.
  previous_hp=-1.
  last_loss=0.
  before_hit=-1.
  momentum=Vector3.ZERO
  inertia=Vector3.ZERO
  pace=0.
  action=0.
  meditation=0.
  guard_weight=0.
  channeling=false
  gesture=0.
  cast_slot=-1
  landing=0.
  previous_height=0.
  turn=0.
  travel=Vector3.ZERO
  if shooting: shooting=ShooterMotion.new()

# Both cameras share the same ground clock, even when the body is hidden.
func ground_step(distance,air,dt):
 var landed=previous_height>0. and air<=0.
 landing=.24 if landed else maxf(0.,landing-dt)
 previous_height=air
 var contact=advance_stride(distance,dt)
 return landed or (contact and air<=0.)

func compression():
 return pulse(.24-landing,0.,.064,.24)

# Match only a visible contact at this foot position. A missed snapshot
# still gives a centered flinch without pointing at an unseen actor.
# A bystander ducks at the flash, then looks back towards the disturbance.
# Do not rotate the unit root, interrupt its order or imply damage.
func notice_blast(points,dt):
 alert_age+=dt
 var closest=100.
 if alert_age>.52:
  for point in points:
   var distance=last_site.distance_squared_to(point)
   if distance<.01 or distance>=closest: continue
   closest=distance
   alert_point=point
   alert_age=dt
 var delta=alert_point-last_site
 var weight=1.-smoothstep(4.,10.,delta.length())
 var bearing=angle_difference(rotation.y,atan2(delta.x,delta.y))
 var look=smoothstep(.055,.32,alert_age)*(1.-smoothstep(1.14,1.97,alert_age))
 glance=clampf(bearing,-1.09,1.09)*look*weight
 startle=pulse(alert_age,.015,.146,.62)*weight

func contact_reaction(unit,events,sight):
 melee_hit=false
 impact_side=0.
 impact_depth=1.
 var closest=.64
 for event in events:
  if event[3]>0.:
   # A visible area strike pushes out from its centre. Prefer a
   # directly matched hit when both arrive during the same frame.
   if closest<.64 or not sight.contains(event[1]): continue
   var radial=unit.p-event[1]
   if radial.length_squared()>event[3]*event[3] or radial.is_zero_approx(): continue
   var kick=radial.normalized().rotated(rotation.y)
   impact_side=-kick.x
   impact_depth=-kick.y
   continue
  var gap=unit.p.distance_squared_to(event[1])
  if gap>=closest or not sight.contains(event[0]) or not sight.contains(event[1]): continue
  var dir=event[0].direction_to(event[1])
  if dir==Vector2.ZERO: continue
  closest=gap
  melee_hit=event[3]==Clash.CONTACT
  var impulse=Basis(Vector3.UP,-rotation.y)*Vector3(dir.x,0.,dir.y)
  impact_side=-impulse.x
  impact_depth=-impulse.z

# A short displacement for a visible, heavy impact. The world removes
# it before interpolating the next simulation position, so visual recoil
# cannot add stride distance or drift into subsequent orders.
func follow_rate():
 # Let a hard hit land before the next path turn takes over the pose.
 # Keep the lag bounded to the first part of a recovery step.
 if hit_time>=.39 or impact_strength<=.76: return 18.
 return lerpf(18.,3.1,smoothstep(.76,1.39,impact_strength)*(1.-smoothstep(.13,.39,hit_time)))

# A planted hind pair or supporting knee must not pivot with a new order.
# Resume steering as the feet come back under the centre of mass.
func steering_rate(mounted):
 if shock<=0. or hit_time>=.61: return 17.
 var planted=1.-smoothstep(.39 if mounted else .29,.61,hit_time)
 return lerpf(17.,.28,planted*shock)

func catch_weight(terrain,mounted):
 if recovery_step<.001: return
 var push=Vector2(-impact_side,-impact_depth).rotated(-rotation.y)
 var distance=(.71 if mounted else .51)*recovery_step
 var start=Vector2(position.x,position.z)
 var finish=start+distance*push
 var lift=terrain.height(finish)-terrain.height(start) if terrain.crowns else 0.
 var recoil_shift=Vector3(push.x*distance,lift,push.y*distance)
 stumble+=recoil_shift
 position+=recoil_shift

func clear_stumble():
 if stumble==Vector3.ZERO: return
 position-=stumble
 stumble=Vector3.ZERO

# Keep the just-lost interval visible through the first stagger beat.
# A second strike starts from the remaining trail, never from full health.
func damage_trail(hp):
 if hit_time>=.65 or hp>=before_hit: return hp
 return lerpf(before_hit,hp,smoothstep(.19,.65,hit_time))

# All parts of a rig use this time, including the mount and the
# bracing foot. Negative values are the approach to a melee strike.
func reaction_time():
 return hit_time-(Clash.BEAT if melee_hit else 0.)

func contact_pending():
 return reaction_time()<0.

func sample_hit(unit,dt):
 previous_cap=unit.get("cap",0.)
 var recovery_end=.68+(Clash.BEAT if melee_hit else 0.)
 if unit.hit<=0. and hit_time>=recovery_end:
  # Let damage text finish fading independently of the recovery pose.
  if hit_time<.94: hit_time+=dt
  last_hit=0.
  previous_hp=unit.get("hp",-1.)
  recovery_step=0.
  buckle=0.
  shock=0.
  return 0.
 if unit.hit>last_hit:
  before_hit=damage_trail(previous_hp) if previous_hp>unit.get("hp",previous_hp) else -1.
  hit_time=0.
  impact_yaw=rotation.y
  var lost=previous_hp-unit.get("hp",previous_hp)
  last_loss=maxf(0.,lost)
  shock=smoothstep(.19,.345,lost/maxf(unit.get("cap",1.),1.))
  catch_delay=.082*fmod(unit.get("id",0)*.618034,1.)
  impact_strength=clampf(.48+lost*4./maxf(unit.get("cap",1.),1.),.48,1.45) if lost>0 else .72
 else: hit_time+=dt
 previous_hp=unit.get("hp",-1.)
 last_hit=unit.hit
 # Express the impulse in the turning actor's current frame. The hit
 # direction in world space stays fixed even if a new order turns the rig.
 if hit_time<recovery_end and rotation.y!=impact_yaw:
  var relative=Vector2(impact_side,impact_depth).rotated(rotation.y-impact_yaw)
  impact_side=relative.x
  impact_depth=relative.y
  impact_yaw=rotation.y
 # Damage labels and the health trail use the simulation clock.
 # Only the physical reaction waits for the incoming weapon.
 var elapsed=reaction_time()
 if elapsed<0.:
  recovery_step=0.
  buckle=0.
  return 0.
 var heavy=smoothstep(.76,1.39,impact_strength)
 recovery_step=heavy*smoothstep(.012,.162,elapsed)*(1.-smoothstep(.274,.65,elapsed))
 # A hard landing follows the initial kick. Stagger the catch across a
 # group so they do not all touch down in the same frame.
 var landing_time=elapsed-catch_delay
 buckle=shock*smoothstep(.035,.205,landing_time)*(1.-smoothstep(.32,.606,landing_time))
 recovery_step=maxf(recovery_step,buckle*.86)
 var reflex=pulse(elapsed,-.025,.055,.24)-.18*pulse(elapsed,.16,.24,.39)
 var stagger=pulse(elapsed,-.023,.103,.398)-.21*pulse(elapsed,.328,.442,.65)
 return impact_strength*lerpf(reflex,stagger,heavy)

func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):
 recover()
 var hit=sample_hit(unit,dt)
 var stride_scale=maxf(.65,scale.y)
 delta_pos.y=0.
 var distance=delta_pos.length()/stride_scale
 var blend=1.-exp(-13.*dt)
 var local=Basis(Vector3.UP,-rotation.y)*delta_pos
 travel=travel.lerp(local.normalized() if distance>.14*dt else Vector3.ZERO,blend)
 var yaw=angle_difference(previous_yaw,rotation.y) if initialized else 0.
 turn=lerpf(turn,clampf(yaw/maxf(.001,dt)*.065,-.33,.33),blend)
 previous_yaw=rotation.y
 # Compare the current stride to the body's slower transfer of weight.
 # Rotate stored motion into the new frame so a pivot alone adds no shove.
 var stride=local.limit_length(5.*dt)/maxf(.001,5.*dt)
 momentum=momentum.rotated(Vector3.UP,-yaw)
 inertia=inertia.rotated(Vector3.UP,-yaw).lerp((stride-momentum).limit_length(),1.-exp(-23.*dt))
 momentum=momentum.lerp(stride,1.-exp(-6.8*dt))
 var air=unit.get("lift",0.)/stride_scale
 var footfall=ground_step(distance,air,dt)
 if buckle>.18: footfall=false
 update_action(unit,dt,clock)
 if unit.k=="shooter":
  if not shooting: shooting=ShooterMotion.new()
  shooting.sample(unit,clock if clock>=0. else breath_time/2.35,dt)
  recoil=shooting.kick
  var pitch=asin(clampf(unit.get("aim",Vector3.ZERO).y,-.7,.7))
  aim_pitch=lerpf(aim_pitch,pitch,blend)
 initialized=true
 breath_time+=dt*2.35
 var step=sin(phase)
 var duck=unit.get("duck",0.)
 var settle=compression()
 var tuck=smoothstep(0.,.58,air)
 if champion_rig:
  if unit.k=="shooter": champion_rig.equip(shooting.held)
  var spell=unit.get("spell",{})
  var seated=unit.k=="wizard" and spell.has("pulses") and spell.get("slot")==2
  meditation=move_toward(meditation,float(seated),dt*(1.66 if seated else 2.45))
  champion_rig.animate(self,null if contact_pending() else overlay,hit,duck,air,settle,unit.get("crawl",0.))
  if ground_shadow: update_shadow(unit)
  return footfall
 var ground=1.-tuck
 var breath=sin(breath_time)*.012*(1.-pace)
 var twist=.34*strike-.19*windup+.13*follow
 var reach=.2*strike-.08*windup
 if unit.k=="warrior": twist*=(-1. if reverse else -.61)
 if unit.k=="king": twist=-.29*strike+.11*windup
 if unit.k=="shooter":
  twist=.034*recoil
  reach=-.057*recoil
 var bounce=(.043*step*step-.025)*pace*ground
 var lift=bounce+air-duck*.37-.092*settle
 torso.position=Vector3(.031*cos(phase)*pace,.879+lift+breath,reach*.32)
 torso.rotation=Vector3(.112*travel.z+reach+.17*duck+.12*settle-.128*hit,
  -.119*step*travel.z+twist+.14*impact_side*hit,.043*cos(phase)*pace-.092*travel.x-turn*.48)
 # Let the resting chest settle onto the trailing leg. Walking, crouching,
 # casting and recoil take back control without moving the foot anchors.
 if not knees.is_empty():
  var idle=(1.-pace)*ground*(1.-duck)*(1.-action)*(1.-settle)
  var weight=.022+.007*sin(breath_time*.47)
  torso.position.x+=weight*idle
  torso.rotation.z+=weight*idle
  torso.rotation.y+=idle*(.145 if unit.k=="warrior" else -.075 if unit.k=="king" else .036)
  torso.rotation.x+=idle*(.071 if unit.k=="shooter" else .024)
 if robe:
  # X and Y are the motion of the right leg in the ground plane.
  # The left leg travels in opposition. Z carries the raised knee.
  robe.set_shader_parameter("stride_drape",Vector3(step*travel.x,step*travel.z,pace*cos(phase)))
 body.material_overlay=overlay
 if head:
  head.rotation=Vector3(-.58*torso.rotation.x+.024*sin(breath_time*.76),
   turn*.72-.58*torso.rotation.y+.059*sin(breath_time*.51)*(1.-pace),-.53*torso.rotation.z)
 if rider:
  rider.position.y=1.5-.879+.078*pace*pow(cos(phase-.36),2)
  rider.rotation.x=.106*pace+.074*sin(phase*2.-.58)*pace+.23*strike
  rider.rotation.z=-turn*.5
 for i in 2:
  var side=2*i-1
  var forward=step*side
  var raised=maxf(0.,cos(phase)*side)*pace*ground
  var hip=legs[i]
  if not hind.is_empty():
   hip.rotation.x=-forward*.49*pace
   hind[i].rotation.x=-hip.rotation.x
   var contact=1.06*cos(hip.rotation.x)
   hip.position.y=contact+.157*raised
   hind[i].position.y=contact+.135*maxf(0.,-cos(phase)*side)*pace
   continue
  var bend=0.
  if not knees.is_empty():
   bend=raised*(.93-.62*duck)+1.93*duck+tuck*(.91+.31*side)+.98*settle*(1.-duck)
  hip.rotation.x=-forward*travel.z*.54*ground-bend*.48-tuck*.16*side
  hip.rotation.z=forward*travel.x*.465*ground+side*(.072*duck+.078*tuck)
  if not knees.is_empty():
   var knee=knees[i]
   knee.rotation.x=bend
   var foot=feet[i]
   # Solve in local space using the exported ankle offset. Keep the sole
   # level in stance, rolling the toe only during the recovery step.
   var chain=hip.basis*knee.basis
   foot.basis=chain.transposed()*Basis(Vector3.RIGHT,.33*raised+.23*tuck)
   var ankle=hip.basis*knee.position+chain*foot.position
   hip.position.y=.201-ankle.y+.126*raised+air+.069*tuck
  else:
   hip.position.y=.864*cos(hip.rotation.x)*cos(hip.rotation.z)+.115*raised
  if not arms.is_empty(): pose_arm(unit.k,i,forward,breath,tuck,settle)
 if unit.k=="wizard" and unit.get("spell",{}).has("pulses") and unit.spell.slot==2:
  torso.position.y=.33+breath
  torso.rotation=Vector3(.08,0,0)
  for i in 2:
   var side=2*i-1
   legs[i].position.y=.32
   legs[i].rotation=Vector3(-1.98,-side*.7,0)
   if not knees.is_empty(): knees[i].rotation.x=2.42
   if not arms.is_empty(): arms[i].rotation=Vector3(-.68,side*.34,side*.2)
 return footfall

func bind_shadow(node):
 if not champion_rig or feet.size()!=2: return
 ground_shadow=ShaderMaterial.new()
 ground_shadow.shader=preload("res://render/shaders/hero_contact.gdshader")
 node.material_override=ground_shadow
 node.scale=Vector3.ONE*1.24
 node.position.y=.014

func update_shadow(unit,terrain=null):
 var grade=Vector2.ZERO
 if terrain:
  var center=Vector2(position.x,position.z)
  var x=Vector2(.32,0.).rotated(-rotation.y)
  var z=Vector2(-x.y,x.x)
  grade=Vector2(terrain.height(center+x)-terrain.height(center-x),terrain.height(center+z)-terrain.height(center-z))/.64
 ground_shadow.set_shader_parameter("grade",grade)
 var root=global_transform.affine_inverse()*champion_rig.rig.global_transform
 for i in 2:
  var joint=champion_rig.rig.get_bone_global_pose(feet[i].bone_idx)
  var ankle=root*joint.origin
  if terrain:
   var at=global_transform*ankle
   ankle.y-=(terrain.support(Vector2(at.x,at.z))-position.y)/scale.y
  ground_shadow.set_shader_parameter("left_ankle" if i else "right_ankle",ankle)
 ground_shadow.set_shader_parameter("prone",unit.get("crawl",0.))

func contact_point():
 # The phase crosses a quarter turn as the recovering foot plants.
 var i=1 if sin(phase)>0. else 0
 var point=position
 if not feet.is_empty():
  point=feet[i].global_position
 elif not hind.is_empty():
  point=legs[i].to_global(Vector3(.2*(2*i-1),-1.,.06))
 else:
  point=legs[i].to_global(Vector3(.12*(2*i-1),-.86,.05))
 point.y=position.y
 return point

func pose_arm(role,i,forward,breath,tuck,settle):
 var side=2*i-1
 var shoulder=arms[i]
 var swing=forward*travel.z*.29+breath*1.9
 var roll=side*(.061+pace*.073)
 var ready=(1.-action)*(1.-tuck)*(1.-pace*.76) if not knees.is_empty() else 0.
 match role:
  "shooter":
   # Shared pitch keeps both hands on the same prop.
   shoulder.rotation=Vector3(.056*pace*sin(phase)+.151*recoil+breath+.21*tuck-.13*settle,0,0)
  "wizard":
   # Raise the focus and open the free hand before releasing the spell.
   var cast=windup+.83*strike
   shoulder.rotation=Vector3(swing*.56+(.29*strike-.21*windup if i else -1.06*cast),
    side*.22*strike,roll+side*(.48*cast+.16*follow))
   if not i: shoulder.rotation.x+=.19*ready
  "king":
   shoulder.rotation=Vector3(swing*.61+(-.94*strike+.12*follow if i else -.3*strike),
    side*.21*strike,roll+side*(.61*strike+.12*follow))
   shoulder.rotation+=Vector3(.23,-.14,-.24)*ready if i else Vector3(-.07,-.15,.075)*ready
  _:
   var arc=1. if reverse else -1.
   if i:
    shoulder.rotation=Vector3(swing-.55*windup+.94*strike+.34*follow,
     arc*(.64*windup-.75*follow),roll+.35*windup+.21*strike)
   else:
    shoulder.rotation=Vector3(swing*.6-.34*strike,-.32*windup,roll-.21*windup-.09*strike)
   shoulder.rotation+=Vector3(.28,-.11,-.25)*ready if i else Vector3(-.12,-.21,.12)*ready
