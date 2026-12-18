extends Node3D

# GLB resources are shared per world. Each actor gets a private skeleton and pose.
const HOUSEHOLD=["lionguard","dawnwatch","sunforge"]
const PREFIX="mixamorig_"
const CASTERS=["wizard","archon","geomancer","stormbinder","tidecaller"]
const UNARMED=["villager","treant","golem"]
var role:String
var style:String
var steed
# Scale the mount in actor space so the stance, contacts and formation
# batch share its footprint. Compensate the rider about the saddle.
const MOUNT_SCALE=1.10

static func supports(key):
 return key.left(-1) in CASTERS+UNARMED+HOUSEHOLD+["cavalry","scout","warrior","sun_knight","stonewarden","reaver","king","shooter","guard","warden","soldier","archer"]

static func load_actor(world,model):
 if not world.champion_scenes.has(model):
  var doc=GLTFDocument.new()
  var state=GLTFState.new()
  if doc.append_from_file("res://art/champions/"+model+".glb",state)!=OK: return null
  world.character_maps.register(state,model)
  var root=doc.generate_scene(state)
  if not root: return null
  preload("res://render/cast_shading.gd").apply(root,model)
  var packed=PackedScene.new()
  var result=packed.pack(root)
  root.free()
  if result!=OK: return null
  world.champion_scenes[model]=packed
 return world.champion_scenes[model].instantiate()

var rig:Skeleton3D
var mesh:MeshInstance3D
var motion=[]
var bones={}
var bind={}
var equipment=[]
var sole_contacts={}
const LEG_JOINTS=["LeftUpLeg","LeftLeg","LeftFoot","RightUpLeg","RightLeg","RightFoot"]
var stance_key=[]
var stance_rotations=[]
var stance_contacts={}
var stance_delta=Vector3.ZERO
var grade=Vector2.ZERO
var shield_carry=0.
var lead_step=0.
var carried=[]
var held_slot=-1
var carried_finishes=[]

func mount(world,actor,model_key,identity=0):
 lead_step=.102 if hash(identity)&1 else -.102
 role=model_key.left(-1)
 var variant=int(model_key.right(1))
 var team=variant%2
 if role in ["cavalry","scout"]:
  steed=preload("res://render/steed.gd").new()
  actor.add_child(steed)
  var mount_scene=load_actor(world,"horse")
  steed.build(mount_scene,identity)
  dress(world,team,steed.body,"horse",1+posmod(hash(identity),5))
  actor.scale*=MOUNT_SCALE
  actor.rider=self
  role="soldier" if role=="cavalry" else "archer"
 style="vanguard" if role=="warrior" else role
 if role in ["king","shooter"]: style+=["","_elf","_dwarf"][variant/2]
 if role in HOUSEHOLD: role="soldier"
 var scene=load_actor(world,style)
 if not scene: return false
 scale*=float({"treant":2.55,"golem":1.54}.get(role,1.))
 add_child(scene)
 rig=scene.find_children("*","Skeleton3D",true,false)[0]
 mesh=scene.find_children("*","MeshInstance3D",true,false)[0]
 # Keep a small shared wardrobe for regular troops. The same soldier
 # keeps the same cloth and metal when rebuilt after leaving sight.
 var uniform_id=1+posmod(hash(identity),4) if style in ["soldier","archer"] or style in HOUSEHOLD else 0
 # Keep the resting guard independent of team or marching order.
 # Rebuilding the rig after a visibility change restores the same grip.
 shield_carry=.5+.5*sin(identity*1.83+.36) if style=="soldier" or style in HOUSEHOLD else 0.
 dress(world,team,mesh,style,0,uniform_id)
 var player=scene.find_children("*","AnimationPlayer",true,false)[0]
 for i in rig.get_bone_count():
  var key=rig.get_bone_name(i).trim_prefix(PREFIX)
  bones[key]=i
  bind[key]=rig.get_bone_global_rest(i).basis.orthonormalized()
 for clip_name in ["walk","run"]:
  var clip=player.get_animation(clip_name)
  var tracks={}
  for i in clip.get_track_count():
   var path=clip.track_get_path(i)
   if not path.get_subname_count(): continue
   var target=String(path.get_subname(0)).trim_prefix(PREFIX)
   if clip.track_get_type(i)==Animation.TYPE_ROTATION_3D: tracks[target]=i
   if target=="Hips" and clip.track_get_type(i)==Animation.TYPE_POSITION_3D: tracks.origin=i
  motion.append([clip,tracks])
 actor.body=mesh
 actor.head=socket("Head")
 for side in ["Right","Left"]:
  actor.feet.append(socket(side+"Foot"))
  actor.arms.append(socket(side+"Hand"))
  if role in ["treant","golem"]: continue
  if side=="Left" and role!="warrior" and role!="soldier": continue
  var prop=preload("res://render/regalia.gd").new()
  add_child(prop)
  var item=role+side+str(team)
  if role=="shooter":
   carried=world.view_model.carried
   item+=style
  if world.regalia.has(item):
   prop.mesh=world.regalia[item][0]
   prop.material_override=world.regalia[item][1]
   prop.surface=null
  else:
   prop.build(world,team,side=="Left",role,variant/2)
   world.regalia[item]=[prop.mesh,prop.material_override]
  equipment.append(prop)
  if role=="shooter":
   var relics=world.view_model.relics
   var lineage=variant/2
   for slot in carried.size():
    var finish=prop.material_override
    if slot in relics.SLOTS and relics.model(relics.SLOTS[slot]):
     finish=relics.finish(relics.SLOTS[slot],lineage,world.view_model.COLORS[lineage])
    carried_finishes.append(finish)
   equip(0)
 return true

func equip(slot):
 if held_slot==slot or slot<0 or slot>=carried.size(): return
 held_slot=slot
 equipment[0].mesh=carried[slot]
 equipment[0].material_override=carried_finishes[slot]

func socket(key):
 var point=BoneAttachment3D.new()
 rig.add_child(point)
 point.bone_idx=bones[key]
 return point

# Convert a rotation around model axes to a local delta on a tilted rest bone.
func rotate_joint(key,angles):
 var id=bones[key]
 var axis=bind[key]
 var delta=axis.transposed()*Basis.from_euler(angles)*axis
 rig.set_bone_pose_rotation(id,(rig.get_bone_rest(id).basis*delta).get_rotation_quaternion())

func blend_joint(key,angles,weight):
 var id=bones[key]
 var from=rig.get_bone_pose_rotation(id)
 rotate_joint(key,angles)
 rig.set_bone_pose_rotation(id,from.slerp(rig.get_bone_pose_rotation(id),weight))

# Aim in the parent's frame. Writing a whole global transform here
# decomposes it back into local translation and scale every frame. Even
# tiny errors then compound across the elbow, hand and skinned vertices.
func point_at_joint(start,end,target):
 var id=bones[start]
 var origin=rig.get_bone_global_pose(id).origin
 var axis=rig.get_bone_global_pose(bones[end]).origin-origin
 var desired=target-origin
 if axis.is_zero_approx() or desired.is_zero_approx(): return
 var parent=rig.get_bone_global_pose(rig.get_bone_parent(id))
 var local=parent.basis.inverse()
 var turn=Quaternion((local*axis).normalized(),(local*desired).normalized())
 rig.set_bone_pose_rotation(id,(turn*rig.get_bone_pose_rotation(id)).normalized())

# Analytic two-link reach, with an elbow pole outside the ribcage.
func reach(side,wrist):
 var arm=side+"Arm"
 var elbow=side+"ForeArm"
 var hand=side+"Hand"
 var pole=Vector3(-.55 if side=="Right" else .55,-1.,-.12)
 solve_limb(arm,elbow,hand,wrist,pole)

func solve_limb(arm,elbow,hand,wrist,pole):
 var shoulder=rig.get_bone_global_pose(bones[arm]).origin
 var a=rig.get_bone_rest(bones[elbow]).origin.length()
 var b=rig.get_bone_rest(bones[hand]).origin.length()
 var axis=(wrist-shoulder).normalized()
 var d=clampf(wrist.distance_to(shoulder),absf(a-b)+.001,a+b-.001)
 var along=(a*a-b*b+d*d)/(2.*d)
 pole=pole.slide(axis).normalized()
 var joint=shoulder+axis*along+pole*sqrt(maxf(0.,a*a-along*along))
 point_at_joint(arm,elbow,joint)
 point_at_joint(elbow,hand,shoulder+axis*d)

# The imported clips run straight ahead. When facing independently of
# travel, plant each ankle along the ground track while the torso aims.
func footwork(actor,duck,air,settle,crawl):
 var travel=actor.travel
 var side_step=smoothstep(.12,.7,absf(travel.x))
 var blend=maxf(duck,maxf(side_step,smoothstep(.03,.6,-travel.z)))
 blend*=actor.pace*(1.-smoothstep(0.,.25,air))*(1.-settle)*(1.-crawl)
 if blend<.001: return
 var hips=bones.Hips
 var base=rig.get_bone_rest(hips)
 var center=rig.get_bone_pose_position(hips)
 var bob=.036*cos(actor.phase*2.)-.105-.32*duck
 var goal=base.origin+Vector3(.044*sin(actor.phase-.94),bob,-.045*duck)
 rig.set_bone_pose_position(hips,center.lerp(goal,blend))
 rig.set_bone_pose_rotation(hips,rig.get_bone_pose_rotation(hips).slerp(base.basis.get_rotation_quaternion(),blend))
 for side in ["Left","Right"]:
  var sign_x=1. if side=="Left" else -1.
  var step=actor.phase+(PI if sign_x<0. else 0.)
  var swing=maxf(0.,cos(step))
  var foot=bones[side+"Foot"]
  var rest=rig.get_bone_global_rest(foot)
  var target=rest.origin
  # Shorter lateral steps and a wider stance keep the knees apart.
  target.x+=sign_x*.052*side_step+.19*travel.x*sin(step)
  target.z+=travel.z*sin(step)*(.365-.12*duck)
  target.y+=swing*swing*(.19-.08*duck)
  plant(side,target,Vector3(-.23*swing*sin(step),0.,0.),blend)

func plant(side,target,tilt,weight):
 var foot=bones[side+"Foot"]
 var ankle=rig.get_bone_global_pose(foot)
 var toe=Basis.from_euler(tilt)*bind[side+"Foot"]
 var level=ankle.basis.get_rotation_quaternion().slerp(toe.get_rotation_quaternion(),weight)
 var pole=Vector3(.26 if side=="Left" else -.26,0.,1.)
 solve_limb(side+"UpLeg",side+"Leg",side+"Foot",ankle.origin.lerp(target,weight),pole)
 var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
 rig.set_bone_pose_rotation(foot,(parent.get_rotation_quaternion().inverse()*level).normalized())

# Extreme points of the skinned soles relative to each ankle at rest.
# The forward projection and heel length differ between the two boots.
const BOOTS={
 "soldier":[
  [Vector3(.110,-.156,.155),Vector3(.097,-.146,.229),Vector3(.050,-.136,.258),Vector3(.013,-.153,.222),Vector3(-.017,-.159,.15),
   Vector3(-.054,-.159,-.014),Vector3(.005,-.157,.108),Vector3(-.042,-.159,-.062),Vector3(-.013,-.157,-.076),Vector3(.031,-.160,-.046)],
  [Vector3(.055,-.162,-.083),Vector3(-.014,-.156,.175),Vector3(-.050,-.142,.206),Vector3(-.099,-.151,.176),
   Vector3(-.109,-.163,.100),Vector3(-.097,-.162,.049),Vector3(.025,-.161,.065),Vector3(-.012,-.151,-.113),Vector3(.007,-.149,-.121),Vector3(.045,-.152,-.107)]],
 "archer":[
  [Vector3(.073,-.173,.113),Vector3(.047,-.165,.202),Vector3(.024,-.159,.220),Vector3(-.018,-.168,.192),
   Vector3(-.039,-.171,-.020),Vector3(-.03,-.171,.085),Vector3(-.027,-.172,-.057),Vector3(-.009,-.170,-.070),Vector3(.030,-.172,-.055)],
  [Vector3(.046,-.171,-.021),Vector3(.009,-.168,.190),Vector3(-.031,-.161,.218),Vector3(-.058,-.164,.203),
   Vector3(-.079,-.173,.106),Vector3(-.078,-.17,.095),Vector3(.025,-.171,.088),Vector3(-.018,-.171,-.057),Vector3(.014,-.172,-.065),Vector3(.037,-.171,-.053)]]
}

# Measure the continuous incline in character space. Stones under one
# heel should bend that knee without swinging the entire torso.
func balance_grade(actor,terrain):
 grade=Vector2.ZERO
 if terrain.crowns.is_empty() or actor.position.y<=.015: return
 var x=Vector2(.34,0.)
 var z=Vector2(0.,.34)
 var at=Vector2(actor.position.x,actor.position.z)
 var uphill=Vector2(terrain.height(at+x)-terrain.height(at-x),terrain.height(at+z)-terrain.height(at-z))
 grade=(uphill/.68).rotated(actor.rotation.y).limit_length(.94)

func boot_lift(terrain,side,point,orientation):
 var lift=-INF
 var next=-INF
 var contact=point
 # The forward tread moves around the toe joint during push-off.
 # Transform it into ankle-relative space before testing the slope.
 var toe=bones[side+"ToeBase"]
 var ankle=Transform3D(bind[side+"Foot"],Vector3.ZERO)
 var roll=ankle*rig.get_bone_pose(toe)*rig.get_bone_rest(toe).affine_inverse()*ankle.inverse()
 for corner in BOOTS[style][0 if side=="Left" else 1]:
  var tread=corner.lerp(roll*corner,smoothstep(.083,.19,corner.z))
  var sample_point=point+orientation*tread
  var floor_y=terrain.support(Vector2(sample_point.x,sample_point.z))
  if floor_y-sample_point.y>lift:
   next=lift
   lift=floor_y-sample_point.y
   contact=Vector3(sample_point.x,floor_y,sample_point.z)
  else: next=maxf(next,floor_y-sample_point.y)
 # One corner can just graze a fracture that the actual leather misses.
 # Bound the lift from an isolated point relative to the next contact.
 sole_contacts[side]=contact
 var scale_y=orientation.y.length()
 # Allow for the tread between sole samples on broken rock.
 return minf(lift,next+.042*scale_y)+.007*scale_y

# Solve the stance after animation, preserving each foot's swing and toe roll.
# The lower support foot limits the pelvis height on a cross-slope.
func follow_ground(actor,terrain):
 var frame=rig.global_transform
 var up=frame.basis.inverse()*Vector3.UP
 var feet=[]
 var lower=INF
 var clearance=INF
 var axes=frame.basis.orthonormalized()
 var support=grade.length()*(1.-actor.pace)*(1.-actor.buckle) if BOOTS.has(style) else 0.
 # Stagger the feet on an incline at rest. Sample the terrain
 # under the new stance before fitting both legs to the ground.
 var walk_load=smoothstep(.16,.56,actor.pace)*(1.-smoothstep(.76,.97,actor.pace)) if BOOTS.has(style) else 0.
 var settled=support*(1.-maxf(actor.windup,maxf(actor.strike,actor.follow)))
 var step=lead_step*settled*2.05
 var spread=.097*settled
 # A breathing idle changes the arms but normally leaves the lower
 # skeleton alone. Key the solved joints by the actual incoming pose.
 var stationary=actor.pace==0. and support>0.
 if stationary:
  var key=[frame,grade,support,step,terrain.show_fragments,terrain.support_mesh,rig.get_bone_pose(bones.Hips)]
  for crown in terrain.crowns:
   if crown.has("summit"): key.append(crown.summit.p)
  for joint in LEG_JOINTS: key.append(rig.get_bone_pose(bones[joint]))
  for toe in ["LeftToeBase","RightToeBase"]: key.append(rig.get_bone_pose(bones[toe]))
  if stance_key==key:
   shift_hips(stance_delta)
   for i in LEG_JOINTS.size(): rig.set_bone_pose_rotation(bones[LEG_JOINTS[i]],stance_rotations[i])
   sole_contacts.assign(stance_contacts)
   return
  stance_key=key
 elif stance_key: stance_key.clear()
 for side in ["Left","Right"]:
  var ankle=rig.get_bone_global_pose(bones[side+"Foot"])
  var target=ankle.origin+Vector3(spread,0.,step)*(1. if side=="Left" else -1.)
  var point=frame*target
  var p=Vector2(point.x,point.z)
  var gap=terrain.support(p)-actor.position.y
  gap=clampf(gap,-.245*actor.scale.y,.43*actor.scale.y)
  var dx=Vector2(.12,0.)
  var dz=Vector2(0.,.12)
  var normal=Vector3(terrain.support(p-dx)-terrain.support(p+dx),.24,terrain.support(p-dz)-terrain.support(p+dz))
  # Fit the standing boot along its actual length. A short sample
  # around the ankle alone misses the crest below the ball of the foot.
  var ankle_limit=.48
  if settled>.001:
   var facing=Vector2(axes.z.x,axes.z.z).normalized()
   var lead=p+facing*(.203*actor.scale.y)
   var heel=p-facing*(.067*actor.scale.y)
   var rise=(terrain.support(lead)-terrain.support(heel))/(.27*actor.scale.y)
   var plane=Vector2(normal.x,normal.z)/normal.y
   var load=smoothstep(.035,.44,settled)
   plane+=facing*(-rise-plane.dot(facing))*load
   normal=Vector3(plane.x,1.,plane.y)
   ankle_limit+=.18*load*absf(facing.dot(plane.normalized()))
  var tilt=Quaternion(Vector3.UP,normal.normalized())
  var weight=1.-smoothstep(.16,.36,(point.y-actor.position.y)/actor.scale.y)
  tilt=Quaternion.IDENTITY.slerp(tilt,weight*minf(1.,ankle_limit/maxf(.001,tilt.get_angle())))
  var sole=axes.transposed()*Basis(tilt)*axes*ankle.basis
  if BOOTS.has(style) and weight>.01:
   # Roll the loaded boot toward the local plane. Keep the toe hinge
   # animated and leave the swinging ankle free during the passing step.
   if walk_load>0.:
    var tread_up=sole*bind[side+"Foot"].transposed().y
    var align=Quaternion(tread_up.normalized(),(axes.transposed()*normal).normalized())
    var roll=walk_load*weight*smoothstep(.53,.97,weight)*.72
    sole=Basis(Quaternion.IDENTITY.slerp(align,roll))*sole
   var orientation=frame.basis*sole*bind[side+"Foot"].transposed()
   var lift=boot_lift(terrain,side,point,orientation)
   # Preserve the swing arc while a running boot leaves the surface.
   var swing=maxf(0.,point.y-actor.position.y-.18*actor.scale.y)
   gap=lerpf(gap,clampf(lift+swing,-.36*actor.scale.y,.48*actor.scale.y),weight)
   clearance=minf(clearance,gap-lift)
   if weight<.76: sole_contacts.erase(side)
  lower=minf(lower,gap)
  feet.append([side,target+up*gap,sole])
 # While walking, one boot carries the body across the crest. Move
 # both targets with the pelvis to keep the relative swing and grip.
 # A full run can still have a suspended phase between contacts.
 if clearance<INF and actor.pace>0.:
  var walking=smoothstep(.03,.27,actor.pace)*(1.-smoothstep(.75,.98,actor.pace))
  var drop=clampf(clearance+.005*actor.scale.y,-.024*actor.scale.y,.073*actor.scale.y)*walking
  lower-=drop
  for foot in feet: foot[1]-=up*drop
 lower=minf(lower,.19*actor.scale.y)
 # Flex both knees under the load. Shift the pelvis uphill while keeping
 # the two ankle targets fixed in world space.
 var brace=settled*smoothstep(.16,.68,support)
 var transfer=Vector3(grade.x,0.,grade.y)*(.066*support+.047*settled+.053*brace)
 # Let the knee take the load over the crest without moving the tread.
 # Bend the supporting knee to brake a descent. Leave the sole
 # targets where they were measured, including on a broken ledge.
 var descent=walk_load*smoothstep(.06,.48,-grade.y)
 # Carry the hips past the ankle at midstance. Keep a flexed knee
 # even when the forward foot has already cleared the crest.
 var midstance=walk_load*(1.-absf(sin(actor.phase)))
 transfer.z+=.074*walk_load
 lower-=(.129*support+.067*settled+.022*brace+.064*walk_load+.042*midstance+.081*descent)*actor.scale.y
 var delta=up*lower+transfer
 shift_hips(delta)
 for foot in feet:
  var side=foot[0]
  var pole=Vector3(.26 if side=="Left" else -.26,0.,1.)
  solve_limb(side+"UpLeg",side+"Leg",side+"Foot",foot[1],pole)
  var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
  var local=parent.inverse()*foot[2]
  rig.set_bone_pose_rotation(bones[side+"Foot"],local.orthonormalized().get_rotation_quaternion())

 if stationary:
  stance_delta=delta
  stance_contacts.assign(sole_contacts)
  stance_rotations.clear()
  for joint in LEG_JOINTS: stance_rotations.append(rig.get_bone_pose_rotation(bones[joint]))

func shift_hips(delta):
 rig.set_bone_pose_position(bones.Hips,rig.get_bone_pose_position(bones.Hips)+delta)
 # Props were positioned in model space before the pelvis moved.
 var shift=global_basis.inverse()*(rig.global_basis*delta)
 for prop in equipment:
  if prop.visible: prop.position+=shift

# Transfer weight to the leading leg. The back foot stays under the
# pelvis when bracing and pushes off during a strike.
func combat_stance(actor,brace):
 var intensity=maxf(brace,maxf(actor.strike,maxf(actor.windup,actor.follow)))
 var amount=intensity*(1.-smoothstep(.1,.72,actor.pace))
 if amount<.001: return
 var lead=1. if actor.reverse or brace>.05 else -1.
 var hips=bones.Hips
 var center=rig.get_bone_pose_position(hips)
 var drive=.16*actor.strike-.1*actor.windup+.075*actor.follow
 center+=Vector3(.045*lead,-.084-.043*brace,drive)*amount
 rig.set_bone_pose_position(hips,center)
 for side in ["Left","Right"]:
  var sign_x=1. if side=="Left" else -1.
  var front=sign_x==lead
  var goal=rig.get_bone_global_rest(bones[side+"Foot"]).origin
  goal.x+=.061*sign_x
  goal.z+=.19+.14*actor.strike if front else -.09
  goal.y+=.065*actor.windup if front else .052*actor.strike
  plant(side,goal,Vector3(0. if front else .17*actor.strike,.12*sign_x,0.),amount)

# Pivot around alternate feet instead of spinning on straight legs.
func pivot_step(angle,weight):
 var hips=bones.Hips
 var center=rig.get_bone_rest(hips).origin
 var beat=sin(angle)
 center+=Vector3(.073*beat,-.145+.044*cos(angle*2.),0.)
 rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips).lerp(center,weight))
 blend_joint("Hips",Vector3(0.,.28*cos(angle),.036*beat),weight)
 blend_joint("Spine",Vector3(.13,-.21*cos(angle-.56),-.13*beat),weight)
 blend_joint("Spine2",Vector3(.055,-.12,.085*beat),weight)
 blend_joint("Head",Vector3(-.13,.28+.15*sin(angle-.7),-.064*beat),weight)
 for side in ["Left","Right"]:
  var sign_x=1. if side=="Left" else -1.
  var raise=maxf(0.,-sign_x*beat)
  var goal=rig.get_bone_global_rest(bones[side+"Foot"]).origin
  goal+=Vector3(sign_x*(.045-.14*raise),.15*raise,-.19*cos(angle))
  plant(side,goal,Vector3(.26*raise,.18*sign_x+.31*cos(angle),0.),weight)

# The pelvis yields to a hard hit. Keep the trailing foot in its previous
# pose while the other leg reaches to catch the moving centre of mass.
func catch_step(actor):
 var force=actor.recovery_step
 var push=Vector3(-actor.impact_side,0.,-actor.impact_depth)
 var support=1. if actor.impact_side<0. else -1.
 var fall=actor.buckle
 var shift=(.235*push-Vector3.UP*.204)*force-Vector3.UP*.298*fall
 var hip=bones.Hips
 rig.set_bone_pose_position(hip,rig.get_bone_pose_position(hip)+shift)
 for side in ["Left","Right"]:
  var outward=1. if side=="Left" else -1.
  var ankle=rig.get_bone_global_pose(bones[side+"Foot"]).origin-shift
  # The receiving foot steps wide. Fold the other knee down, bringing
  # the trailing foot behind the hips instead of skating through the ground.
  if fall>0.:
   var rest=rig.get_bone_global_rest(bones[side+"Foot"]).origin
   var brace=Vector3(.163*outward,rest.y,.305 if outward==support else -.39)
   ankle=ankle.lerp(brace+.23*push,fall)
  if outward==support:
   var lift=actor.pulse(actor.reaction_time(),.035,.14,.286)
   ankle+=force*(.43*push+Vector3(.072*outward,.192*lift,0.))
  var fold=-.75*fall if outward!=support else 0.
  plant(side,ankle,Vector3(fold,0.,0.),1.)

# Let unhurt troops duck close to a blast. Preserve both animated ankle
# transforms so the supporting foot stays planted and the other can swing.
func shelter(actor,weight):
 var hip=bones.Hips
 var depth=(.314+.083*sin(actor.breath_time*.48))*(1.-.38*actor.pace)
 var shift=Vector3(.073*sin(actor.breath_time),-depth,-.092)*weight
 rig.set_bone_pose_position(hip,rig.get_bone_pose_position(hip)+shift)
 for side in ["Left","Right"]:
  var foot=bones[side+"Foot"]
  var ankle=rig.get_bone_global_pose(foot)
  # Follow the animated knee plane at onset. Forcing a fixed pole on
  # a bent running leg would snap the knee sideways on the first frame.
  var thigh=rig.get_bone_global_pose(bones[side+"UpLeg"]).origin
  var knee=rig.get_bone_global_pose(bones[side+"Leg"]).origin
  var axis=thigh.direction_to(ankle.origin)
  var bend=(knee-thigh).slide(axis)
  var pole=Vector3(.34 if side=="Left" else -.34,0.,1.).slide(axis).normalized()
  if bend.length_squared()>.000001:
   var toward=bend.normalized().signed_angle_to(pole,axis)
   pole=bend.normalized().rotated(axis,toward*smoothstep(.0,1.,weight))
  solve_limb(side+"UpLeg",side+"Leg",side+"Foot",ankle.origin-shift,pole)
  var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
  rig.set_bone_pose_rotation(foot,(parent.inverse()*ankle.basis).get_rotation_quaternion())

func animate(actor,overlay,impact,duck=0.,air=0.,settle=0.,crawl=0.):
 if not sole_contacts.is_empty(): sole_contacts.clear()
 mesh.material_overlay=overlay
 var running=smoothstep(.55,.98,actor.pace)
 var stride=actor.phase/TAU
 var walk=motion[0][0]
 var run=motion[1][0]
 var tw=stride*walk.length
 var tr=stride*run.length
 var tuck=smoothstep(0.,.58,air)
 var weight=actor.pace*(1.-tuck)*(1.-duck)*(1.-crawl)
 if steed:
  weight=0.
  steed.trot(actor,overlay,impact)
  var seat_offset=Vector3.UP*.95
  rotation.x=.036+.115*actor.pace+steed.rotation.x*.65
  var saddle=Vector3(0.,.47+steed.bounce*.46,-.19)+seat_offset
  position=steed.transform*saddle-Basis(Vector3.RIGHT,steed.rotation.x*.65)*seat_offset/MOUNT_SCALE
  scale=Vector3.ONE*(.96/MOUNT_SCALE)
 for key in ["Hips","LeftUpLeg","LeftLeg","LeftFoot","LeftToeBase","RightUpLeg","RightLeg","RightFoot","RightToeBase"]:
  var id=bones[key]
  var from=walk.rotation_track_interpolate(motion[0][1][key],tw)
  var to=run.rotation_track_interpolate(motion[1][1][key],tr)
  var rest=rig.get_bone_rest(id).basis.get_rotation_quaternion()
  rig.set_bone_pose_rotation(id,rest.slerp(from.slerp(to,running),weight))
 var origin=walk.position_track_interpolate(motion[0][1].origin,tw)
 var fast=run.position_track_interpolate(motion[1][1].origin,tr)
 var hip=rig.get_bone_rest(bones.Hips).origin
 var breath=.014*sin(actor.breath_time)
 var drive=0. if role=="shooter" else actor.strike
 var wind=0. if role=="shooter" else actor.windup
 var recover=0. if role=="shooter" else actor.follow
 # Read the animated thigh so counter-swing follows either source clip.
 var thigh=rig.get_bone_global_pose(bones.RightUpLeg).basis*bind.RightUpLeg.transposed()
 var swing=clampf(-thigh.get_euler().x*1.65,-1.,1.)
 var arc=-1. if actor.reverse else 1.
 var lean=.22*duck+.14*settle+weight*.15+.036+breath+drive*.15-impact*.14*actor.impact_depth
 # The attack clock jumps from zero to one on the cue. Fade out
 # the mounted guard with the swing instead of dropping both hands
 # before the sword has begun to move.
 var mounted_blade=steed and role=="soldier"
 # Both cuts stay on the sword side. Reversing the full infantry
 # stroke would carry the glove through the horse's neck.
 if mounted_blade: arc=.26+.14*arc
 var committed=maxf(wind,maxf(drive,recover)) if mounted_blade else actor.action
 var idle=(1.-actor.pace)*(1.-committed)*(1.-actor.gesture)
 var shift=idle*sin(actor.breath_time*.43)
 var reaction=impact*actor.impact_side
 var recoil_depth=impact*actor.impact_depth
 var balance=actor.inertia*(1.-tuck)*(1.-crawl)*(1.-actor.meditation)
 if steed: balance*=.35
 if steed:
  lean-=.15*recoil_depth
  reaction*=1.32
 var twist=.14+.21*reaction+arc*(wind*.54-drive*.83-recover*.21)+swing*.12
 # A thrust keeps the sword shoulder forward through contact.
 if style=="soldier" and not steed and actor.quick_contact:
  twist=lerpf(twist,.31+.12*arc,drive)
 var transfer=Vector3(0,-.033*drive,.058*drive)
 if mounted_blade:
  # Rise into the stirrups, load the sword side and settle into the
  # saddle again as the elbow folds. All three pulses end at rest.
  transfer=Vector3(.018*wind-.069*drive-.038*recover,.036*wind+.045*drive-.028*recover,.078*drive-.035*wind)
  reaction+=.51*drive-.32*wind+.19*recover
 rig.set_bone_pose_position(bones.Hips,hip.lerp(origin.lerp(fast,running),weight)+transfer)
 if not steed and role in ["soldier","archer"] and running>0.:
  # The shared running clip suspends both boots for most of a half-step.
  # Compress the vertical arc, keeping a brief flight before each landing.
  var flight=.5+.5*cos(actor.phase*2.-1.73)
  var dip=(.016+.077*flight)*running*weight
  rig.set_bone_pose_position(bones.Hips,rig.get_bone_pose_position(bones.Hips)-Vector3.UP*dip)
 var seat=smoothstep(0.,1.,actor.meditation)
 if seat>0.:
  # Fold the knees first. Lowering the pelvis linearly would bury
  # the feet halfway through sitting or standing.
  var fold=sin(PI*seat)
  lean=lerpf(lean,.08+breath,seat)+.32*fold
  twist*=1.-seat
  var drop=0.
  for side in ["Left","Right"]:
   var outward=1. if side=="Left" else -1.
   blend_joint(side+"UpLeg",Vector3(-1.64,outward*.78,0),seat)
   blend_joint(side+"Leg",Vector3(1.96,-outward*.82,0),seat)
   blend_joint(side+"Foot",Vector3(-.38,0,0),seat)
   var ankle=bones[side+"Foot"]
   drop+=.5*(rig.get_bone_global_pose(ankle).origin.y-rig.get_bone_global_rest(ankle).origin.y)
  var center=rig.get_bone_pose_position(bones.Hips)-Vector3.UP*drop
  center.y=lerpf(center.y,.34+breath,smoothstep(.55,1.,seat))
  rig.set_bone_pose_position(bones.Hips,center)
 elif steed:
  for side in ["Left","Right"]:
   var sign_x=1. if side=="Left" else -1.
   rotate_joint(side+"UpLeg",Vector3(-.87,0,sign_x*.71))
   rotate_joint(side+"Leg",Vector3(1.14,0,-sign_x*.68))
   rotate_joint(side+"Foot",Vector3(-.34,0,0))
 elif duck+air+settle>0.:
  var lowering=0.
  var transition=smoothstep(0.,.62,maxf(duck,maxf(tuck,settle)))
  for side in ["Left","Right"]:
   var bend=1.87*duck+.95*settle+tuck*(1.26 if side=="Left" else .75)
   blend_joint(side+"UpLeg",Vector3.RIGHT*(-.5*bend-.25*tuck),transition)
   blend_joint(side+"Leg",Vector3.RIGHT*bend,transition)
   blend_joint(side+"Foot",Vector3.RIGHT*(-.5*bend),transition)
   var foot=bones[side+"Foot"]
   lowering+=.5*(rig.get_bone_global_pose(foot).origin.y-rig.get_bone_global_rest(foot).origin.y)
  var origin_hip=rig.get_bone_pose_position(bones.Hips)
  var lowered=hip-Vector3.UP*lowering*(1.-tuck)
  rig.set_bone_pose_position(bones.Hips,origin_hip.lerp(lowered,transition)+Vector3.UP*air)
 if role=="shooter":
  footwork(actor,duck,air,settle,crawl)
  var pivot=rig.get_bone_pose_position(bones.Hips)
  rotation.x=1.44*crawl
  var slide=.052*crawl*actor.pace*sin(actor.phase)
  position=Vector3(slide,lerpf(pivot.y,.22,crawl),0.)-basis*pivot
  twist+=.11*crawl*actor.pace*sin(actor.phase-.48)
  lean+=.045*crawl*actor.pace*cos(2.*actor.phase)
  lean-=crawl*.38
  lean-=.064*actor.recoil+.29*actor.aim_pitch
  twist+=actor.shooting.roll+.095*actor.shooting.tilt
  if crawl>0.001:
   for side in ["Left","Right"]:
    var step=sin(actor.phase)*(1. if side=="Left" else -1.)
    var flare=(.19+.17*actor.pace*(1.+step))*(1. if side=="Left" else -1.)
    blend_joint(side+"UpLeg",Vector3(-.18*actor.pace*(1.+step),0.,flare),crawl)
    blend_joint(side+"Leg",Vector3(.17+.36*actor.pace*(1.+step),0,0),crawl)
 # Bring different resting shield heights into the same guard as a
 # frontal blow lands. Leave the side and back exposed to flanking hits.
 var intercept=0.
 var yield_back=0.
 if style=="soldier" and not steed:
  # Clear the previous frame's wrist compensation before solving
  # the new elbow. LeftHand has no walking track of its own.
  rig.set_bone_pose_rotation(bones.LeftHand,rig.get_bone_rest(bones.LeftHand).basis.get_rotation_quaternion())
 if style=="soldier" and not steed and actor.melee_hit and actor.hit_time<.28:
  var approach=actor.reaction_time()
  intercept=smoothstep(-actor.Clash.BEAT,-.01,approach)*(1.-smoothstep(.023,.19,approach))
  intercept*=smoothstep(.52,.92,actor.impact_depth)*(1.-actor.buckle)
  # Keep the boss in place through the contact frame. Let the arm
  # absorb the blow after the blade has stopped, then recover.
  yield_back=smoothstep(.024,.081,approach)*(1.-smoothstep(.082,.18,approach))
 var brace=maxf(actor.guard_weight,.61*intercept)
 if role in ["warrior","reaver","stonewarden","sun_knight","guard","warden","soldier"] and not steed:
  combat_stance(actor,brace)
 if actor.recovery_step>.001 and not steed and role in ["soldier","archer"] and air<=0.:
  catch_step(actor)
 lean+=.16*brace
 twist-=.29*brace
 if role in CASTERS and seat==0.:
  lean+=.19*drive-.11*wind-.055*recover
  twist+=.076*wind*sin(actor.breath_time*1.73)
 if role=="villager":
  lean+=.32*actor.burden+.48*actor.work*drive
  twist*=1.-.69*actor.work
 if role=="archer":
  twist=.12-.48*wind-.3*drive+.11*reaction
  lean=.065+weight*.13-.085*wind-.12*recoil_depth
 if role=="king":
  twist=.11+.12*shift-.26*wind+.39*drive
  lean=.035+breath+.066*drive-.14*recoil_depth
 # Counterbalance with the shoulders as the leading foot lands.
 if role in ["soldier","archer"]:
  lean-=.23*actor.impact_depth*actor.recovery_step
  reaction+=.63*actor.impact_side*actor.recovery_step
  if not steed:
   lean+=actor.buckle*(.71+.23*actor.impact_depth)
   twist+=.32*actor.impact_side*actor.buckle
  else:
   lean+=.37*actor.buckle
 # Let the head lead the shoulders. Keep the lower body on its original
 # stride and yield to attacks, captures and direct damage reactions.
 var attention=(1.-committed)*(1.-actor.recovery_step)*(1.-tuck)
 var glance=actor.glance*attention
 var startle=actor.startle*attention
 if not steed and BOOTS.has(style) and actor.startle>.001 and actor.hit_time>.65:
  # A nearby shock interrupts posture even during a march. Give direct
  # damage reactions and committed actions priority over the reflex.
  var recoil=actor.startle*(1.-actor.strike)*(1.-actor.gesture)
  if recoil>.001:
   shelter(actor,recoil)
   lean+=.49*recoil
   twist+=.23*sin(actor.breath_time)*recoil
   startle=maxf(startle,recoil*.77)
 if role in ["soldier","archer"]:
  var lookout=attention*idle*sin(actor.breath_time*.38+.65)
  glance+=.395*lookout
  lean+=.11*lookout
  shift+=lookout*1.4
 # Lift the shield by bending the elbow and turning the shoulder
 # behind it. Relax both arms before the attack or guard pose takes over.
 var carry=idle*attention*shield_carry*(1.-brace)*(1.-seat)*(1.-actor.buckle)
 if intercept>0.:
  carry=lerpf(carry,.58*idle*attention,intercept)
 if not steed:
  twist-=.27*carry
  lean+=.114*carry
 twist+=.34*glance
 lean+=.19*balance.z+.32*startle
 # On horseback keep the guard clear of the neck. Carry the blade
 # higher over broken ground, then yield to the committed attack.
 var mounted_guard=0.
 var release=0.
 var incline=grade*attention
 if steed:
  # Rotate the spine around the seated hips. Both spine pivots
  # sit above the saddle, so a one-to-one rotation still leaves
  # the shoulders downhill of the rider's centre of support.
  lean-=1.83*actor.rotation.x
  if mounted_blade:
   mounted_guard=(1.-brace)*(1.-actor.buckle)*(1.-steed.rise)*(1.-actor.recovery_step)
   # Keep the shield outside the neck as the uphill shoulder rises.
   carry=mounted_guard*(.26+.42*shield_carry)*(1.-.29*drive)
   twist-=.12*carry
  twist-=.16*steed.lead*idle
  incline.x=4.38*actor.rotation.z
 elif BOOTS.has(style):
  # Hinge forward climbing, sit back on descents, and turn the chest
  # slightly over the leading knee. The head keeps looking ahead.
  var loaded=incline.length()*(1.-actor.pace)
  # The arm opposite the climbing leg drives the shoulders on
  # each uphill step. Shorten the counter-swing during an attack.
  var effort=actor.pace*smoothstep(.08,.64,incline.y)*attention
  twist+=lead_step*2.1*loaded+.22*effort*swing
  lean+=effort*(.12+.06*absf(swing))
  # Hips sit back while the chest stays over the planted knee.
  # Avoid leaning the whole spine away from the direction of travel.
  var braking=actor.pace*smoothstep(.06,.48,-incline.y)
  var march_load=actor.pace*attention*(1.-actor.buckle)
  lean+=.57*incline.y+.205*incline.length()+.36*braking
  lean+=.23*march_load*smoothstep(.02,.65,actor.position.y)*(1.-smoothstep(.16,.55,incline.y))
  incline.x*=1.59
 else: incline=Vector2.ZERO
 rotate_joint("Spine",Vector3(lean*.6,twist*.52,-actor.turn*.27+.036*shift-.21*balance.x+.12*reaction-.21*incline.x))
 rotate_joint("Spine2",Vector3(lean*.4,twist*.48,.032+breath+.115*reaction-.093*incline.x))
 var look=Vector3(-lean*.64-crawl*.9-.19*recoil_depth+.35*startle,
  actor.turn-.76*twist+.89*glance+.055*sin(actor.breath_time*.49)+.09*idle*sin(actor.breath_time*.67),-.025+.14*reaction)
 if steed:
  # The usual neck compensation would undo the slope correction.
  look.x-=.31*actor.rotation.x
  look.y-=.18*steed.lead*idle
  look.z+=.23*actor.rotation.z-.115*actor.rotation.x
 rotate_joint("Head",look)
 var sword_arm=Vector3(-.17+swing*.29-wind*.94-drive*.76,-.17+arc*(wind*.49-drive*.88),.28-wind*.48)
 var elbow=Vector3(-.52+breath-.38*wind+.36*drive,.09,.12)
 if mounted_guard>0.:
  # Cut from the outside of the horse's head. The elbow opens as
  # the blade goes forward, then folds on the return stroke.
  var guard=.38+.21*steed.lead+.16*actor.pace-.57*actor.rotation.x
  release=smoothstep(.3,.9,recover)
  var sweep=arc*(.24*wind-.45*drive)-.37*recover+.18*release
  sword_arm=sword_arm.lerp(Vector3(-.22-.17*guard-.32*wind-.75*drive+.37*recover-.27*release,-.21+sweep,.45-.14*wind+.17*drive+.28*recover+.14*release),mounted_guard)
  elbow=elbow.lerp(Vector3(-.62-.42*guard-.31*wind+.52*drive+breath,.11,.18),mounted_guard)
 rotate_joint("RightArm",sword_arm)
 rotate_joint("RightForeArm",elbow)
 rotate_joint("LeftArm",Vector3(-.24-swing*.18+.23*drive,.1,-.28))
 rotate_joint("LeftForeArm",Vector3(-.68-breath+.15*drive,-.17,-.19))
 if role in ["reaver","stonewarden","sun_knight","king","guard","warden","archer"]:
  var heavy=role in ["stonewarden","reaver"] or style=="king_dwarf"
  rotate_joint("LeftArm",Vector3(.11-.39*swing-.53*wind,.04,-.32 if heavy else -.49))
  rotate_joint("LeftForeArm",Vector3(-.29-breath-.53*wind,-.05,-.1))
 if role=="king":
  # Acknowledge a capture with the free hand, keeping the crown steady.
  rotate_joint("RightArm",Vector3(-.13+.026*shift,-.12,.34))
  rotate_joint("RightForeArm",Vector3(-.54+breath,.09,.12))
  rotate_joint("LeftArm",Vector3(-.2-.58*wind-1.15*drive-.39*recover,.11,-.4-.42*drive))
  rotate_joint("LeftForeArm",Vector3(-.47-.72*wind+.21*drive,-.18,-.15))
 if role=="archer":
  var ready=actor.pulse(1.-actor.action,0.,.24,.96)
  var draw=actor.pulse(1.-actor.action,.15,.39,.56)
  var height=rig.get_bone_global_pose(bones.RightArm).origin.y
  var rest=rig.get_bone_global_pose(bones.RightHand).origin
  reach("Right",rest.lerp(Vector3(-.12,height-.045,.73),ready))
  var loose=rig.get_bone_global_pose(bones.LeftHand).origin
  var pull=Vector3(.045+.12*draw,height-.08+.14*draw,.47-.41*draw)
  reach("Left",loose.lerp(pull,ready))
 if carry>.001:
  # Keep the shield on the outside shoulder as the torso moves
  # across the saddle. Leave the infantry guard unchanged.
  var outboard=0.
  if mounted_blade: outboard=mounted_guard*(.05+.34*drive+.33*maxf(0.,-actor.rotation.x))
  rotate_joint("LeftArm",Vector3(-.24-swing*.18-.48*carry,.1+.32*carry,-.28-.18*carry+outboard))
  rotate_joint("LeftForeArm",Vector3(-.68-breath-.58*carry,-.17-.21*carry,-.19))
  if not steed: rotate_joint("RightForeArm",Vector3(-.52+breath-.32*carry,.09,.12+.13*carry))
 # Draw the shield back towards the ribs on the loaded stride.
 # Keep the elbow free to swing, yielding to guard and attack poses.
 if role=="soldier" and not steed and actor.pace>.001:
  var march=actor.pace*attention*(1.-committed)*(1.-brace)*(1.-actor.buckle)
  # Tuck the elbow towards the ribs when carrying the shield up a
  # bank. Let the sword hand counterbalance the loaded shield.
  var uphill=march*smoothstep(.06,.57,grade.y)
  var downhill=march*smoothstep(.06,.48,-grade.y)
  if uphill>.001:
   blend_joint("RightArm",Vector3(.17+.53*swing,-.32,.5),uphill)
   blend_joint("RightForeArm",Vector3(-.87+.33*swing,.14,.19),uphill)
  rotate_joint("LeftArm",Vector3(-.24-swing*.18+.23*drive-.48*carry+.32*march+.36*uphill+.64*downhill,.1+.32*carry+.18*march,-.28-.18*carry-.21*march))
  rotate_joint("LeftForeArm",Vector3(-.68-breath+.15*drive-.58*carry-(.54+.14*swing)*march-.46*uphill-.4*downhill,-.17-.21*carry,-.19))
 if brace>.001:
  rotate_joint("LeftArm",Vector3(-.24-.59*brace,.1+.23*brace,-.28+.17*brace))
  rotate_joint("LeftForeArm",Vector3(-.68-.47*brace,-.17-.24*brace,-.19))
 if role in CASTERS:
  var hold=actor.gesture*(1.-seat)
  var lift=hold if actor.cast_slot==3 else 0.
  var gather=hold if actor.cast_slot==0 else 0.
  var point=hold if actor.cast_slot==1 else 0.
  var ward=hold if actor.cast_slot==2 else 0.
  var circle=.14*hold*sin(actor.breath_time*2.1)
  rotate_joint("RightArm",Vector3(-.14+.36*swing-.49*wind-.5*lift+.23*point,-.12,.17+circle*.6+.28*gather))
  rotate_joint("RightForeArm",Vector3(-.88+.18*drive-.21*ward,.05,.08))
  rotate_joint("LeftArm",Vector3(-.31-.24*swing-1.18*drive-.95*lift-.69*point-.24*gather,
   .2+circle+.35*ward,-.32+.42*wind+circle-.72*gather-.32*lift))
  rotate_joint("LeftForeArm",Vector3(-.48-1.02*wind+.28*drive+.77*point+.35*lift,-.18-.64*ward,-.2))
  rotate_joint("LeftHand",Vector3(.35*gather-.59*point+.19*lift,circle,.47*ward+.2*lift))
 elif role in UNARMED:
  rotate_joint("LeftArm",Vector3(-.13-.45*swing-.75*drive,0,-.43))
  rotate_joint("LeftForeArm",Vector3(-.16-.16*weight,0,-.13))
  rotate_joint("RightArm",Vector3(-.13+.45*swing-.92*wind,0,.43))
  rotate_joint("RightForeArm",Vector3(-.16-.16*weight-.6*drive,0,.13))
  if role=="villager":
   for side in ["Left","Right"]:
    var s=1. if side=="Left" else -1.
    var effort=actor.work
    if actor.building and side=="Left": effort*=.32
    blend_joint(side+"Arm",Vector3(-.62-.81*wind+.17*drive,-s*.11,-s*.28),effort)
    blend_joint(side+"ForeArm",Vector3(-.34-.81*wind,s*.14,-s*.25),effort)
    if actor.burden>0.:
     var shoulder=rig.get_bone_global_pose(bones[side+"Arm"]).origin
     var palm=rig.get_bone_global_pose(bones[side+"Hand"]).origin
     var strap=shoulder+Vector3(-s*.112,-.29+.054*s*swing,.15)
     reach(side,palm.lerp(strap,actor.burden))
 elif role=="shooter":
  rotate_joint("RightArm",Vector3(-.28+actor.recoil*.18,-.17,.53))
  rotate_joint("RightForeArm",Vector3(-1.46-actor.recoil*.23,-.15,.33))
  rotate_joint("LeftArm",Vector3(-.89+actor.recoil*.18,-.32,-.57))
  rotate_joint("LeftForeArm",Vector3(-.95-actor.recoil*.23,-.37,-.5))
  var shoulder=rig.get_bone_global_pose(bones.RightArm).origin
  var shot=actor.shooting
  var dip=.19*shot.change+.075*shot.tilt+.058*impact
  var aim=actor.aim_pitch*(1.-shot.tilt)*(1.-shot.change)
  var anchor=shoulder+Vector3(.118+.06*shot.tilt,-.233+.04*actor.recoil+.23*aim-dip,.36-shot.travel-.065*shot.change)
  var frame=Basis.from_euler(Vector3(shot.pitch+aim-1.6*dip-.03*shot.seat,
   PI+.12+.08*shot.tilt+.13*reaction,.04+.22*reaction+shot.roll+.52*shot.tilt+.24*shot.change))
  if held_slot in preload("res://sim/arsenal.gd").BOMBS:
   anchor+=Vector3(.1,.048,-.11)
   reach("Right",anchor+frame*Vector3(.024,-.095,.027))
   reach("Left",shoulder+Vector3(.51,-.49,.17))
  elif held_slot==4:
   reach("Right",anchor+frame*Vector3(.038,-.116,.103))
   reach("Left",anchor+frame*Vector3(-.044,-.132,.021))
  else:
   reach("Right",anchor+frame*Vector3(.052,-.147,.146))
   var glove=Vector3(-.073,-.138,-.16)+Vector3(-.1,-.105,.2)*shot.hand
   reach("Left",anchor+frame*glove)
  equipment[0].transform=Transform3D(frame.scaled_local(Vector3.ONE*.81),anchor)
  return
 # Drive the wrist forward on the sword side, keeping the blade
 # in line with the shield during the short contact hold.
 var thrust=drive if style=="soldier" and not steed and actor.quick_contact else 0.
 if thrust>.001:
  var palm=rig.get_bone_global_pose(bones.RightHand).origin
  # Close ranks shorten the stroke once the approach has stopped.
  # Lift the point to meet a shield raised back into guard.
  var extension=smoothstep(.04,.4,actor.pace)
  var guard=Vector3(-.38,1.40,.355)
  reach("Right",palm.lerp(guard.lerp(Vector3(-.38,1.39,.437),extension),thrust))
 if startle>.001:
  blend_joint("LeftArm",Vector3(-1.06,.15,-.76),startle)
  blend_joint("LeftForeArm",Vector3(-1.34,-.5,-.3),startle)
 if actor.recovery_step>.001 and role in ["soldier","archer"]:
  blend_joint("LeftArm",Vector3(-.54,.23,-1.22),actor.recovery_step*.83)
  blend_joint("RightArm",Vector3(-.59,-.23,1.08),actor.recovery_step*.83)
 for prop in equipment: prop.visible=seat<.42
 if role=="villager":
  equipment[0].visible=actor.building and actor.work>.22
  if not equipment[0].visible: return
 if seat>0.:
  for side in ["Right","Left"]:
   var palm=rig.get_bone_global_pose(bones[side+"Hand"]).origin
   var knee=Vector3(.34 if side=="Left" else -.34,.5+breath,.32)
   reach(side,palm.lerp(knee,seat))
  if seat>=.42: return
 for i in equipment.size():
  var key="RightHand" if i==0 else "LeftHand"
  var hand=rig.get_bone_global_pose(bones[key])
  var basis=hand.basis*bind[key].transposed()
  var grip=hand.origin+basis*Vector3(-.015 if i==0 else .028,-.102,.05)
  if style!="vanguard":
   var finger=rig.get_bone_global_rest(bones[key+"Middle4"]).origin-rig.get_bone_global_rest(bones[key]).origin
   var length=clampf(finger.length(),.16,.26)
   grip=hand.origin+basis*Vector3((-.075 if i==0 else .075)*length,-.398*length,finger.z*.54)
  var angle=Vector3(.045,.42+.24*drive,.07)
  if i==0:
   angle=Vector3(.68+.18*swing-.85*wind+1.02*drive+.42*recover,-.18+arc*(.44*wind-.82*drive),.32+.19*wind)
  if i==0 and thrust>.001:
   angle=angle.lerp(Vector3(1.43,.0,.0),thrust)
  if i==0 and mounted_guard>.001:
   var pitch=.63+.16*steed.lead-.5*actor.rotation.x
   # Let the point fall forward past the shoulder, clear of the
   # saddle cloth, before bending the elbow back into guard.
   var cut=pitch-.21*wind+.58*drive+1.03*recover+.32*release
   var bearing=-.19+arc*(.29*wind-.57*drive)+.19*drive-.61*recover+.54*release
   angle=angle.lerp(Vector3(cut,bearing,.39-.18*release),mounted_guard)
  if role=="villager": angle=Vector3(.71-1.08*wind+1.12*drive,-.08,.12)
  if role=="king": angle=Vector3(.63+.034*shift,-.18,.26)
  if i==0 and role=="warrior": angle.z=.08+.19*wind
  if i==1 and carry>0.: angle=angle.lerp(Vector3(-.08,.02,-.17),carry)
  if i==1 and brace>0.: angle=angle.lerp(Vector3(.025,.03,-.09),brace)
  var size=Vector3.ONE
  if role in CASTERS:
   angle=Vector3(.04+.45*drive+.09*swing,.15,.07)
   size.y=clampf(grip.y, .93,1.13)
   angle.z+=.036*sin(actor.breath_time)
  elif role=="archer":
   angle=Vector3(.13,.46,.18).lerp(Vector3(-.04,0.,.04),actor.pulse(1.-actor.action,0.,.24,.96))
  elif role in ["reaver","stonewarden","warden"]:
   size=Vector3(1.64,1.16,1.32)
   angle.z=.05
   angle.x+=.28
  elif role=="sun_knight":
   angle.z=.04
   size.y=1.24
  elif role=="king":
   angle.z=.05
   angle.x+=.26
  elif style in HOUSEHOLD:
   size*=1.08 if style=="sunforge" else .98
   if i==1:
    grip=hand.origin+basis*Vector3(.02,-.078,.044)
    angle.y=.25
  elif role=="soldier": size*=.8
  if i==1 and intercept>.001:
   angle=angle.lerp(Vector3(.062+.13*yield_back,.39+.12*yield_back,-.09),intercept)
  var prop_basis=Basis.from_euler(angle).scaled_local(size)
  if i==1 and intercept>.001:
   # Match the two sword extensions above. Keep the palm on the
   # shield handle as the elbow takes up the change in reach.
   var extension=smoothstep(.04,.4,actor.pace)
   var center=Vector3(.45,1.405,.41).lerp(Vector3(.38,1.36,.41),extension)
   center+=Vector3(.018,-.037,-.105)*yield_back
   var correction=center-grip-prop_basis*equipment[i].mesh.get_aabb().get_center()
   reach("Left",hand.origin+correction.limit_length(.25)*intercept)
   var wrist=rig.get_bone_global_pose(bones.LeftHand).origin
   # Counter the elbow rotation so the fingers retain their grip.
   var forearm=rig.get_bone_global_pose(bones.LeftForeArm).basis
   var local_hand=forearm.inverse()*hand.basis
   rig.set_bone_pose_rotation(bones.LeftHand,local_hand.orthonormalized().get_rotation_quaternion())
   grip+=wrist-hand.origin
  equipment[i].transform=Transform3D(prop_basis,grip)

# Shared finishes for bay, seal brown, sorrel, grey and dun.
# Stable unit identities keep the same coat after visibility changes.
const COATS=[Vector3.ZERO,Vector3(1.,1.,1.),Vector3(.39,.43,.54),
 Vector3(1.37,.83,.6),Vector3(1.66,1.67,1.72),Vector3(1.65,1.39,.96)]

func dress(world,team,target,model,coat=0,uniform_id=0):
 var surfaces=target.mesh.get_surface_count()
 for i in surfaces:
  var source=target.mesh.surface_get_material(i)
  var key=[source.get_instance_id(),team,coat,uniform_id]
  if not world.champion_materials.has(key):
   var fresh=finish(world,team,source,model)
   if uniform_id: fresh.set_shader_parameter("livery",uniform_id)
   if coat: fresh.set_shader_parameter("coat",COATS[coat])
   world.champion_materials[key]=fresh
  var material=world.champion_materials[key]
  if surfaces==1: target.material_override=material
  else: target.set_surface_override_material(i,material)

func finish(world,team,source,model):
 var material=ShaderMaterial.new()
 material.shader=preload("res://render/shaders/champion.gdshader")
 preload("res://render/cast_profiles.gd").dress(material,model)
 material.set_shader_parameter("dye",source.albedo_texture)
 material.set_shader_parameter("tooling",source.normal_texture)
 material.set_shader_parameter("finish",source.metallic_texture)
 material.set_shader_parameter("ember",team==1)
 var valley=world.kit.warrior0.surface_get_material(0)
 for slot in ["vault","skyline"]:
  material.set_shader_parameter(slot,valley.get_shader_parameter(slot))
 return material
