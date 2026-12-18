extends RefCounted
# The distant batches share two team meshes per troop, baked from the live rig.
const TROOPS=["soldier","archer","cavalry","scout"]
var groups={}
var counts={}
var shader=ShaderMaterial.new()

var contacts=MultiMesh.new()
var contact_count=0
var hoof_count=0
var boot_count=0
const BOOT_LIMIT=128
const BODY_LIMIT=512
const HOOF_LIMIT=256
var stride_contact=false
var fallen_mounts=[]
var contact_material=ShaderMaterial.new()
const Arcana=preload("res://sim/arcana.gd")

func prepare_contacts(world):
 var patch=PlaneMesh.new()
 patch.subdivide_depth=4
 patch.subdivide_width=2
 contact_material.shader=preload("res://render/shaders/troop_contact.gdshader")
 contact_material.set_shader_parameter("radius",Arcana.RANGE)
 contact_material.set_shader_parameter("height",Arcana.HEIGHT)
 patch.material=contact_material
 contacts.transform_format=MultiMesh.TRANSFORM_3D
 contacts.use_custom_data=true
 contacts.mesh=patch
 contacts.instance_count=BODY_LIMIT+HOOF_LIMIT+BOOT_LIMIT
 contacts.visible_instance_count=0
 var node=MultiMeshInstance3D.new()
 node.multimesh=contacts
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.extra_cull_margin=1.6
 world.add_child(node)

# Limit the arc swept by the hooves on the first frame of a sharp turn.
# Ease into the final bearing at the existing follow rate.
static func mount_heading(yaw,target,rate,dt):
 var delta=angle_difference(yaw,target)
 var blend=1.-exp(-minf(17.,rate)*dt)
 return yaw+clampf(delta*blend,-4.6*dt,4.6*dt)

# An idle horse stands slightly across the line of travel. Keep its
# bearing stable while stopped and square up again on the first stride.
func resting_heading(actor,target,terrain=null,site=null):
 if not actor.champion_rig or not actor.champion_rig.steed or actor.pace>=.65: return target
 var idle=(1.-smoothstep(.0,.65,actor.pace))*(1.-actor.action)*(1.-actor.recovery_step)
 var angle=.215*actor.champion_rig.steed.lead
 # A horse standing across a bank can share the climb across both
 # axles by turning into the grade. Sample the unshifted saddle position so
 # the visual spacing adjustment cannot feed back into the bearing.
 if terrain and terrain.crowns and actor.position.y>.01 and idle>.0:
  var p=Vector2(actor.position.x,actor.position.z)
  var side=Vector2(cos(target),-sin(target))*.5
  var rise=terrain.height(p+side)-terrain.height(p-side)
  if absf(rise)>.13:
   # A horse already looking downhill turns towards the descent.
   # Blend through the contour to avoid flipping when orders rotate.
   var along=-side.orthogonal()
   var climb=terrain.height(p+along)-terrain.height(p-along)
   var turn=.51*signf(rise)*(2.*smoothstep(-.26,.04,climb)-1.)
   var room=turn_room(site) if site!=null else 1.
   angle=lerpf(angle,turn+.61*angle,room*smoothstep(.13,.62,absf(rise)))
 return target+angle*idle

# A quarter turn swings the nose and tail into both adjacent files.
# Use simulation centres to skip this rider even during interpolation.
func turn_room(site:Vector2) -> float:
 var cell=Vector2i((site/3.).floor())
 var nearest=9.
 for x in range(cell.x-1,cell.x+2):
  for y in range(cell.y-1,cell.y+2):
   var nearby=saddles.get(Vector2i(x,y))
   if not nearby: continue
   for horse in nearby:
    var d=site.distance_squared_to(horse)
    if d<.0001: continue
    if d<=4.: return 0.
    nearest=minf(nearest,d)
 return smoothstep(4.,8.41,nearest)

# Open the stance across a slope when standing at ease. The face
# used by targeting never changes. Resume the order bearing on motion.
static func foot_heading(actor,target,identity):
 if actor.pace>=.44 or actor.action>0. or actor.recovery_step>0.: return target
 var rest=1.-smoothstep(.0,.44,actor.pace)
 return target+.135*sin(identity*2.25+.81)*rest*(1.-actor.buckle)

# A cavalry unit's simulation centre is under its saddle. Leave room
# for the neck and muzzle when a visible hero stands in front of it.
# Keep selection, range and pathfinding at the simulation position.
static func mount_space(p:Vector2,yaw:float,size:float,heroes:Array[Vector2]) -> Vector2:
 var forward=Vector2(sin(yaw),cos(yaw))
 var back=0.
 for hero in heroes:
  var delta=hero-p
  if delta.length_squared()>4.: continue
  var along=forward.dot(delta)
  if along<=0.: continue
  var lateral=absf(forward.cross(delta))
  var room=clampf(1.24*size+.41-along,0.,.44)
  back=maxf(back,room*smoothstep(.0,.54,along)*(1.-smoothstep(.18,.81,lateral)))
 return p-forward*back

# The centre of a formation remains at the simulation coordinates.
# On raised ground allow a short step out from the file. Keep only
# visible saddles in the local grid so hidden units cannot affect poses.
var saddles={}
var rocks:Array[Vector3]=[]
func index_saddles(units,team,sight,crowns):
 saddles.clear()
 rocks.clear()
 if crowns.is_empty(): return
 for b in units:
  if b.k in ["mountain","gold"] and b.hp>0.:
   for crown in crowns:
    if b.p.distance_squared_to(crown.summit.p)<225.:
     rocks.append(Vector3(b.p.x,b.p.y,b.r))
     break
   continue
  if b.k not in ["cavalry","scout"] or b.hp<=0 or b.has("carrier"): continue
  for crown in crowns:
   if b.p.distance_squared_to(crown.summit.p)>196.: continue
   if b.t!=team and not sight.detects(b): break
   var cell=Vector2i((b.p/3.).floor())
   if not saddles.has(cell): saddles[cell]=[]
   saddles[cell].append(b.p)
   break

# A walking file needs more clearance along the length of a horse
# than across its shoulders. Balance pressure on both sides of a file
# so only the ends fan out, and guide the rider past visible heroes.
func file_room(p:Vector2,forward:Vector2,mounted=false,heroes=[],turn:float=-1.) -> Vector2:
 var push=Vector2.ZERO
 # When marching, visit both ranks in one pass. Keep their lateral
 # pressure separate from the near-file braking and hero clearance.
 var fan=Vector2.ZERO
 var reach=4.7 if turn>=0. else 2.9
 var low=Vector2i(((p-Vector2.ONE*reach)/3.).floor())
 var high=Vector2i(((p+Vector2.ONE*reach)/3.).floor())
 var side=forward.orthogonal()
 for x in range(low.x,high.x+1):
  for y in range(low.y,high.y+1):
   var nearby=saddles.get(Vector2i(x,y))
   if not nearby: continue
   for horse in nearby:
    var d:Vector2=horse-p
    var gap=d.length_squared()
    if gap<.0001: continue
    if gap<=8.41:
     var along=d.dot(forward)
     var across=d.dot(side)
     if mounted:
      var weight=1.-smoothstep(1.72,2.9,absf(along))
      # Only brake behind a horse in the same file. A passing
      # diagonal neighbour should not force the trailing rider back.
      weight*=1.-smoothstep(.25,.79,absf(across))
      push-=forward*clampf(along,-1.,1.)*weight*.69
      push-=side*clampf(across*2.,-1.,1.)*weight*.095
     else:
      var weight=1.-smoothstep(1.74,2.78,sqrt(gap))
      push-=d.normalized()*weight*smoothstep(.0,.46,along)
    if turn<0. or gap>22.09: continue
    var length=sqrt(gap)
    var alignment=smoothstep(.76,.89,absf(d.dot(forward))/length)
    if alignment<=0.: continue
    var weight=alignment*(1.-.5*smoothstep(2.35,3.45,length)-.5*smoothstep(3.75,4.7,length))
    # An oblique file needs shoulder clearance even after the turn
    # finishes. Move outwards across the direction of travel, using
    # the second rank so the inner saddles move apart as well.
    var flank=d-forward*d.dot(forward)
    var width=flank.length()
    var lateral=flank*(smoothstep(.05,.31,width/length)/maxf(width,.001))
    fan-=weight*(d/length*turn+lateral*(1.-turn))
 if mounted:
  for hero in heroes:
   var delta=hero-p
   if delta.length_squared()>6.25: continue
   var cross_track=delta.dot(side)
   var length_weight=1.-smoothstep(.72,2.11,absf(delta.dot(forward)))
   var flank=1.-smoothstep(.34,1.58,absf(cross_track))
   push-=side*clampf(cross_track*6.,-1.,1.)*length_weight*flank*1.05
 return push.limit_length(1.)+fan.limit_length(1.5)*.34

# Navigation clears the saddle. Keep the muzzle and tail clear of
# rock faces as well, within the same half-metre display allowance.
func clear_rocks(center:Vector2,yaw:float,size:float,offset:Vector2) -> Vector2:
 var axis=Vector2(sin(yaw),cos(yaw))
 for rock in rocks:
  var delta=Vector2(rock.x,rock.y)-center-offset
  if delta.length_squared()>16.: continue
  var along=clampf(delta.dot(axis),-.72*size,1.19*size)
  var near=delta-axis*along
  var distance=near.length()
  if distance<rock.z+.23:
   offset-=near*((rock.z+.23-distance)/maxf(.01,distance))
 return offset

# Refit the ground at the displayed point. Put the translation in
# stumble so neither acquiring nor releasing a stance advances gait.
func spread(actor,unit,terrain,mounted,dt,clearance=Vector2.ZERO,heroes=[]):
 if terrain.crowns.is_empty() and actor.footing==Vector2.ZERO: return
 var start=Vector2(actor.position.x,actor.position.z)
 var target=Vector2.ZERO
 var free=(1.-actor.action)*(1.-actor.recovery_step)
 var moving=smoothstep(.03,.68,actor.pace)
 if free>.0 and terrain.crowns and actor.position.y>.01 and saddles:
  var forward=Vector2(sin(unit.face),cos(unit.face))
  var offset=start-terrain.crowns[0].summit.p
  if terrain.crowns.size()>1 and offset.length_squared()>Arcana.RANGE*Arcana.RANGE:
   offset=start-terrain.crowns[1].summit.p
  var stagger=sin(unit.id*1.92+.41)
  target=offset.limit_length(3.)*.089
  target+=forward.orthogonal()*(stagger*.076)
  if mounted:
   target-=forward*(.14+.145*cos(unit.id*2.13))
  # Query at the simulation point to exclude the rider's own saddle
  # even when model interpolation lags behind the march.
  var turn=-1.
  if mounted and moving>0.: turn=smoothstep(.05,.52,absf(angle_difference(actor.rotation.y,unit.face)))
  var room=file_room(unit.p,forward,mounted,heroes,turn)
  # Keep the foot soldiers behind the tail while the files are at rest.
  if not mounted:
   target+=room*.58
  target=target.lerp(room*(.96 if mounted else .63),moving)
  if mounted and rocks:
   target=clear_rocks(start,actor.rotation.y,actor.scale.z,target)
  target=target.limit_length(.49 if mounted else .63)*free*smoothstep(.02,.8,actor.position.y)
 actor.footing=actor.footing.move_toward(target,dt*2.65)
 if actor.footing==Vector2.ZERO: return
 # Share the displacement budget with clearance for a nearby hero.
 # Walking lag belongs to the actual stride, not this constraint.
 if mounted:
  actor.footing=(actor.footing+clearance).limit_length(.51)-clearance
 var lift=terrain.height(start+actor.footing)-actor.position.y
 var shift=Vector3(actor.footing.x,lift,actor.footing.y)
 actor.position+=shift
 actor.stumble+=shift

# Sample the two axles of a mount on the actual visible surface. Keep
# the saddle close to level across the slope while the hooves follow it.
func align_mount(actor,terrain):
 if terrain.crowns.is_empty():
  if actor.rotation.x!=0. or actor.rotation.z!=0.: actor.rotation=Vector3(0.,actor.rotation.y,0.)
  return
 var center=Vector2(actor.position.x,actor.position.z)
 var yaw=actor.rotation.y
 var half_stride=Vector2(sin(yaw),cos(yaw))*.63*actor.scale.z
 var front=terrain.height(center+half_stride)
 var rear=terrain.height(center-half_stride)
 var side=half_stride.orthogonal()*.44
 var cross_grade=terrain.height(center+side)-terrain.height(center-side)
 var pitch=clampf(atan2(rear-front,2.*half_stride.length()),-.64,.64)
 var bank=clampf(atan2(cross_grade,2.*side.length()),-.29,.29)
 # The hooves can take up the residual rise independently. Keep the
 # barrel closer to level while the rider crosses a steep shoulder.
 pitch*=1.-.14*smoothstep(.20,.55,absf(pitch))
 actor.rotation=Vector3(pitch,yaw,bank)
 # Lower the saddle and rider together so the loaded legs can flex.
 # Keep a proportional reserve for the foot solver at high ledges.
 var load_shift=mount_compression(actor)
 actor.position.y=(front+rear)*.5-load_shift

static func mount_compression(actor):
 var incline=Vector2(actor.rotation.x,actor.rotation.z).length()
 # Reserve enough knee extension to brace across a steep bank.
 return .029*actor.scale.y*smoothstep(.12,.55,incline)*(1.-actor.pace)

func contact(actor,mounted,boots=false):
 if contact_count-hoof_count-boot_count>=BODY_LIMIT: return
 contacts.set_instance_transform(contact_count,actor.transform)
 contacts.set_instance_custom_data(contact_count,Color(float(mounted),0.,0.,float(boots)))
 contact_count+=1

# Use the existing contact batch for the midpoint of each grounded boot.
# The ankle alone would trail behind the toes during push-off.
func boot_contacts(actor,terrain):
 if boot_count+2>BOOT_LIMIT or not actor.champion_rig: return false
 var model=actor.champion_rig
 var rig=model.rig
 var frame=rig.global_transform
 var basis=Basis(Vector3.UP,actor.rotation.y).scaled(actor.scale)
 for side in ["Left","Right"]:
  if model.sole_contacts.has(side):
   # The highest point under the tilted sole may be a heel or toe on
   # a projecting stone. Use the same contact as the leg solver.
   var support=model.sole_contacts[side]
   contacts.set_instance_transform(contact_count,Transform3D(basis,support))
   contacts.set_instance_custom_data(contact_count,Color(0.,.96,0.,1.))
   contact_count+=1
   boot_count+=1
   continue
  var heel=frame*rig.get_bone_global_pose(model.bones[side+"Foot"]).origin
  var toe=frame*rig.get_bone_global_pose(model.bones[side+"ToeBase"]).origin
  var point=heel.lerp(toe,.55)
  var floor_y=terrain.support(Vector2(point.x,point.z)) if terrain.crowns else 0.
  var clearance=(minf(toe.y,heel.y-.06*actor.scale.y)-floor_y)/actor.scale.y
  var weight=1.-smoothstep(.052,.158,clearance)
  if weight<.01: continue
  point.y=floor_y
  contacts.set_instance_transform(contact_count,Transform3D(basis,point))
  contacts.set_instance_custom_data(contact_count,Color(0.,weight*.82,0.,1.))
  contact_count+=1
  boot_count+=1
 return true

func fallen_contact(actor,opacity):
 if contact_count-hoof_count-boot_count>=BODY_LIMIT: return
 var model=actor.champion_rig
 var hip=model.transform*model.rig.get_bone_pose_position(model.bones.Hips)
 var weight=opacity*(1.-smoothstep(.23,.68,hip.y))
 if weight<.01: return
 var size=Vector3(.58,1.,.94)
 contacts.set_instance_transform(contact_count,actor.transform*Transform3D(Basis.from_scale(size),hip))
 contacts.set_instance_custom_data(contact_count,Color(1.,0.,weight*.72,0.))
 contact_count+=1

# Reuse the formation shadow batch for a prone rider and mount.
func landing_contacts(actor):
 if contact_count-hoof_count-boot_count+2>BODY_LIMIT: return
 var model=actor.champion_rig
 var mount=model.steed
 var hip=model.transform*model.rig.get_bone_pose_position(model.bones.Hips)
 var chest=mount.transform*(Vector3.UP*1.14)
 if chest.y<1.:
  var center=actor.transform*chest
  var axis=actor.basis.z*.64
  fallen_mounts.append([center-axis,center+axis,1.-smoothstep(.36,1.,chest.y)])
 for point in [hip,chest]:
  var weight=1.-smoothstep(.24,1.36,point.y)
  if weight<.01: continue
  var size=Vector3(.64,1.,1.) if point==hip else Vector3(.84,1.,1.21)
  var pose=actor.transform*Transform3D(Basis.from_scale(size),point)
  contacts.set_instance_transform(contact_count,pose)
  contacts.set_instance_custom_data(contact_count,Color(1.,0.,weight,0.))
  contact_count+=1

# Keep the cosmetic sidestep independent of navigation and stride distance.
# Move sideways around the nearest fallen barrel, never stack impulses.
func avoid_mount(actor,terrain,dt):
 if fallen_mounts.is_empty() and actor.sidestep==Vector3.ZERO: return
 var target=Vector3.ZERO
 var nearest=1.12
 for body in fallen_mounts:
  var p=actor.position
  if p.distance_squared_to(body[0])>7.: continue
  p.y=body[0].y
  var delta=p-Geometry3D.get_closest_point_to_segment(p,body[0],body[1])
  var distance=delta.length()
  if distance>=nearest: continue
  nearest=distance
  if actor.sidestep.dot(delta)<-.002 and distance>.2: continue
  if distance<.06 or actor.sidestep.dot(delta)<-.002:
   delta=actor.sidestep if actor.sidestep.length_squared()>.001 else actor.basis.x
  target=delta.normalized()*minf(.81,1.12-distance)*body[2]
 actor.sidestep=actor.sidestep.move_toward(target,dt*3.45)
 var shift=actor.sidestep
 if terrain.crowns:
  var start=Vector2(actor.position.x,actor.position.z)
  shift.y=terrain.height(start+Vector2(shift.x,shift.z))-terrain.height(start)
 actor.stumble+=shift
 actor.position+=shift

# Close mounts share the existing contact draw. Keep a separate limit so
# a crowd of riders can never starve distant troops of their body shadows.
func hoof_contacts(actor,terrain):
 if hoof_count+4>HOOF_LIMIT: return
 var mount=actor.champion_rig.steed
 var rig=mount.rig
 var basis=Basis(Vector3.UP,actor.rotation.y).scaled(actor.scale)
 var frame=rig.global_transform
 for i in 4:
  # The ankle joint trails the middle of the shoe, especially when
  # the heel lifts on a bank. Project the actual sole, including its
  # lateral offset on the rear legs, rather than the ankle pivot.
  var point=mount.sole_centre(frame,i)
  var floor_y=terrain.support(Vector2(point.x,point.z)) if terrain.crowns else 0.
  var gap=(point.y-floor_y)/actor.scale.y
  var weight=1.-smoothstep(.038,.245,gap)
  if weight<.01: continue
  point.y=floor_y
  contacts.set_instance_transform(contact_count,Transform3D(basis,point))
  contacts.set_instance_custom_data(contact_count,Color(1.,weight,0.,0.))
  contact_count+=1
  hoof_count+=1

func _init():
 shader.shader=preload("res://render/shaders/formation.gdshader")

func prepare(world,k):
 var file=FileAccess.open("res://art/champions/"+k+".lod",FileAccess.READ)
 if not file: return # Allow a fresh bake from the full rigs.
 var data=file.get_var()
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=data[0]
 arrays[Mesh.ARRAY_NORMAL]=data[1]
 arrays[Mesh.ARRAY_TEX_UV]=data[2]
 arrays[Mesh.ARRAY_INDEX]=data[4]
 var meshes=[]
 for team in 2:
  var colors=PackedColorArray()
  for c in data[3]:
   var dye=smoothstep(.014,.092,minf(c.g,c.b)-c.r)
   var banner=world.COLORS[team]*clampf(c.v*2.8,.94,1.64)
   var paint=c.lerp(banner,dye)
   colors.append(Color(paint.r,paint.g,paint.b,1.))
  arrays[Mesh.ARRAY_COLOR]=colors
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(0,shader)
  meshes.append(mesh)
 for variant in 6:
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.use_colors=true
  batch.use_custom_data=true
  batch.mesh=meshes[variant%2]
  var node=MultiMeshInstance3D.new()
  node.multimesh=batch
  node.visible=false
  world.add_child(node)
  var id=k+str(variant)
  groups[id]=node
  counts[id]=0

func start(crowns=[]):
 contact_count=0
 hoof_count=0
 boot_count=0
 fallen_mounts.clear()
 contact_material.set_shader_parameter("summit_count",crowns.size())
 if not crowns.is_empty():
  var a=crowns[0].summit.p
  var b=crowns[-1].summit.p
  contact_material.set_shader_parameter("summits",Vector4(a.x,a.y,b.x,b.y))
 for id in counts: counts[id]=0

func add(id,actor,unit,delta,dt,terrain=null):
 if not groups.has(id): return false
 var m=groups[id].multimesh
 var i=counts[id]
 if m.instance_count==0:
  m.instance_count=160
  # Explicit white keeps instance tint from suppressing vertex colours on OpenGL.
  for slot in m.instance_count: m.set_instance_color(slot,Color.WHITE)
 if i>=m.instance_count: return false
 stride_contact=actor.advance_stride(Vector2(delta.x,delta.z).length()/maxf(.65,actor.scale.y),dt)
 actor.update_action(unit,dt,-1.)
 actor.initialized=true
 actor.previous_yaw=actor.rotation.y
 var swing=.5+.46*actor.strike-.27*actor.windup+.13*actor.follow
 actor.sample_hit(unit,dt)
 if actor.buckle>.18: stride_contact=false
 if terrain:
  var mounted=unit.k in ["cavalry","scout"]
  actor.catch_weight(terrain,mounted)
  if not mounted: avoid_mount(actor,terrain,dt)
 m.set_instance_transform(i,actor.transform)
 var flash=0. if actor.contact_pending() else unit.hit/.13
 if actor.recovery_step>.001:
  # Negative swing selects a directional stagger. Reuse the two action
  # channels while recovering, without growing the instance buffer.
  swing=-4.-atan2(actor.impact_depth,actor.impact_side)
  flash=actor.recovery_step if unit.hit>0. else -actor.recovery_step
 m.set_instance_custom_data(i,Color(fposmod(actor.phase,TAU)/TAU,actor.pace*(1.-actor.buckle),flash,swing))
 counts[id]+=1
 return true

func finish():
 contacts.visible_instance_count=contact_count
 for id in counts:
  var node=groups[id]
  node.visible=counts[id]>0
  if node.visible: node.multimesh.visible_instance_count=counts[id]
