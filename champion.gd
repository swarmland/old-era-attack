extends Node3D

# GLB resources are shared per world. Each actor gets a private skeleton and pose.
const HOUSEHOLD=["lionguard","dawnwatch","sunforge"]
const PREFIX="mixamorig_"
const CASTERS=["wizard","archon","geomancer","stormbinder","tidecaller"]
const UNARMED=["villager","treant","golem"]
var role:String
var style:String
var steed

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
  preload("res://cast_shading.gd").apply(root,model)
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
var carried=[]
var held_slot=0
var stride=0.

func mount(world,actor,model_key):
 role=model_key.left(-1)
 var variant=int(model_key.right(1))
 var team=variant%2
 if role in ["cavalry","scout"]:
  steed=preload("res://steed.gd").new()
  actor.add_child(steed)
  var mount_scene=load_actor(world,"horse")
  steed.build(mount_scene)
  dress(world,team,steed.body)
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
 dress(world,team,mesh)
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
  if role in UNARMED: continue
  if side=="Left" and role!="warrior" and role!="soldier": continue
  var prop=preload("res://regalia.gd").new()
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
 return true

func equip(slot):
 if held_slot==slot or slot<0 or slot>=carried.size(): return
 held_slot=slot
 equipment[0].mesh=carried[slot]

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
 var shoulder=rig.get_bone_global_pose(bones[arm]).origin
 var a=rig.get_bone_rest(bones[elbow]).origin.length()
 var b=rig.get_bone_rest(bones[hand]).origin.length()
 var axis=(wrist-shoulder).normalized()
 var d=clampf(wrist.distance_to(shoulder),absf(a-b)+.001,a+b-.001)
 var along=(a*a-b*b+d*d)/(2.*d)
 var pole=Vector3(-.55 if side=="Right" else .55,-1.,-.12).slide(axis).normalized()
 var joint=shoulder+axis*along+pole*sqrt(maxf(0.,a*a-along*along))
 point_at_joint(arm,elbow,joint)
 point_at_joint(elbow,hand,shoulder+axis*d)

func animate(actor,distance,overlay,impact,duck=0.,air=0.,settle=0.,seated=false,crawl=0.):
 mesh.material_overlay=overlay
 var running=smoothstep(.55,.98,actor.pace)
 stride=fposmod(stride+minf(distance,.25)/lerpf(1.55,2.55,running),1.)
 var walk=motion[0][0]
 var run=motion[1][0]
 var tw=stride*walk.length
 var tr=stride*run.length
 var tuck=smoothstep(0.,.58,air)
 var weight=actor.pace*(1.-tuck)*(1.-duck)*(1.-crawl)
 if steed:
  weight=0.
  steed.trot(actor,distance,overlay)
  rotation.x=.036+.115*actor.pace
  position=Vector3(0.,.47+steed.bounce,-.19)
  scale=Vector3.ONE*.96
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
 var lean=.22*duck+.14*settle+weight*.15+.036+breath+drive*.15-impact*.14
 var twist=.14+arc*(wind*.54-drive*.83-recover*.21)+swing*.12
 rig.set_bone_pose_position(bones.Hips,hip.lerp(origin.lerp(fast,running),weight)+Vector3(0,-.033*drive,.058*drive))
 if seated:
  lean=.08+breath
  twist=0.
  rig.set_bone_pose_position(bones.Hips,Vector3(hip.x,.34+breath,hip.z))
  for side in ["Left","Right"]:
   var outward=1. if side=="Left" else -1.
   rotate_joint(side+"UpLeg",Vector3(-1.64,outward*.78,0))
   rotate_joint(side+"Leg",Vector3(1.96,-outward*.82,0))
   rotate_joint(side+"Foot",Vector3(-.38,0,0))
 elif steed:
  for side in ["Left","Right"]:
   var sign_x=1. if side=="Left" else -1.
   rotate_joint(side+"UpLeg",Vector3(-.98,0,sign_x*.64))
   rotate_joint(side+"Leg",Vector3(1.27,0,-sign_x*.64))
   rotate_joint(side+"Foot",Vector3(-.34,0,0))
 elif duck+air+settle>0.:
  var lowering=0.
  for side in ["Left","Right"]:
   var bend=1.87*duck+.95*settle+tuck*(1.26 if side=="Left" else .75)
   rotate_joint(side+"UpLeg",Vector3.RIGHT*(-.5*bend-.25*tuck))
   rotate_joint(side+"Leg",Vector3.RIGHT*bend)
   rotate_joint(side+"Foot",Vector3.RIGHT*(-.5*bend))
   var foot=bones[side+"Foot"]
   lowering+=.5*(rig.get_bone_global_pose(foot).origin.y-rig.get_bone_global_rest(foot).origin.y)
  rig.set_bone_pose_position(bones.Hips,hip+Vector3.UP*(air-lowering*(1.-tuck)))
 if role=="shooter":
  var pivot=rig.get_bone_pose_position(bones.Hips)
  rotation.x=1.44*crawl
  position=Vector3.UP*lerpf(pivot.y,.22,crawl)-basis*pivot
  lean-=crawl*.38
  lean-=.064*actor.recoil+.29*actor.aim_pitch
  twist+=actor.shooting.roll+.095*actor.shooting.tilt
  if crawl>0.:
   for side in ["Left","Right"]:
    var step=sin(actor.phase)*(1. if side=="Left" else -1.)
    rotate_joint(side+"UpLeg",Vector3(-.12*actor.pace*(1.+step),0.,(.2 if side=="Left" else -.2))*crawl)
    rotate_joint(side+"Leg",Vector3(.16+.3*actor.pace*(1.+step),0,0)*crawl)
 var brace=actor.guard_weight
 lean+=.16*brace
 twist-=.29*brace
 if role in CASTERS and not seated:
  lean+=.19*drive-.11*wind-.055*recover
  twist+=.076*wind*sin(actor.breath_time*1.73)
 rotate_joint("Spine",Vector3(lean*.6,twist*.52,-actor.turn*.27))
 rotate_joint("Spine2",Vector3(lean*.4,twist*.48,.032+breath))
 rotate_joint("Head",Vector3(-lean*.64-crawl*.9,actor.turn-.76*twist+.055*sin(actor.breath_time*.49),-.025))
 rotate_joint("RightArm",Vector3(-.17+swing*.29-wind*.94-drive*.76,-.17+arc*(wind*.49-drive*.88),.28-wind*.48))
 rotate_joint("RightForeArm",Vector3(-.52+breath-.38*wind+.36*drive,.09,.12))
 rotate_joint("LeftArm",Vector3(-.24-swing*.18+.23*drive,.1,-.28))
 rotate_joint("LeftForeArm",Vector3(-.68-breath+.15*drive,-.17,-.19))
 if role in ["reaver","stonewarden","sun_knight","king","guard","warden","archer"]:
  var heavy=role in ["stonewarden","reaver"] or style=="king_dwarf"
  rotate_joint("LeftArm",Vector3(.11-.39*swing-.53*wind,.04,-.32 if heavy else -.49))
  rotate_joint("LeftForeArm",Vector3(-.29-breath-.53*wind,-.05,-.1))
 if brace>.001:
  rotate_joint("LeftArm",Vector3(-.24-.59*brace,.1+.23*brace,-.28+.17*brace))
  rotate_joint("LeftForeArm",Vector3(-.68-.47*brace,-.17-.24*brace,-.19))
 if role in CASTERS:
  var lift=actor.gesture if actor.cast_slot==3 else 0.
  var circle=.14*actor.gesture*sin(actor.breath_time*2.1)
  rotate_joint("RightArm",Vector3(-.14+.36*swing-.49*wind-.36*lift,-.12,.17+circle*.6))
  rotate_joint("RightForeArm",Vector3(-.88+.18*drive,.05,.08))
  rotate_joint("LeftArm",Vector3(-.31-.24*swing-1.18*drive-.42*lift,.2+circle,-.32+.42*wind+circle))
  rotate_joint("LeftForeArm",Vector3(-.48-1.02*wind+.28*drive,-.18,-.2))
 elif role in UNARMED:
  rotate_joint("LeftArm",Vector3(-.13-.45*swing-.75*drive,0,-.43))
  rotate_joint("LeftForeArm",Vector3(-.16-.16*weight,0,-.13))
  rotate_joint("RightArm",Vector3(-.13+.45*swing-.92*wind,0,.43))
  rotate_joint("RightForeArm",Vector3(-.16-.16*weight-.6*drive,0,.13))
 elif role=="shooter":
  rotate_joint("RightArm",Vector3(-.28+actor.recoil*.18,-.17,.53))
  rotate_joint("RightForeArm",Vector3(-1.46-actor.recoil*.23,-.15,.33))
  rotate_joint("LeftArm",Vector3(-.89+actor.recoil*.18,-.32,-.57))
  rotate_joint("LeftForeArm",Vector3(-.95-actor.recoil*.23,-.37,-.5))
  var shoulder=rig.get_bone_global_pose(bones.RightArm).origin
  var shot=actor.shooting
  var dip=.19*shot.change+.075*shot.tilt
  var aim=actor.aim_pitch*(1.-shot.tilt)*(1.-shot.change)
  var anchor=shoulder+Vector3(.118+.06*shot.tilt,-.233+.04*actor.recoil+.23*aim-dip,.36-shot.travel-.065*shot.change)
  var frame=Basis.from_euler(Vector3(shot.pitch+aim-1.6*dip-.03*shot.seat,
   PI+.12+.08*shot.tilt,.04+shot.roll+.52*shot.tilt+.24*shot.change))
  if held_slot in preload("res://arsenal.gd").BOMBS:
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
 for prop in equipment: prop.visible=not seated
 if seated:
  reach("Right",Vector3(-.34,.5,.32))
  reach("Left",Vector3(.34,.5,.32))
  return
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
  if i==0 and role=="warrior": angle.z=.08+.19*wind
  if i==1 and brace>0.: angle=angle.lerp(Vector3(.025,.03,-.09),brace)
  var size=Vector3.ONE
  if role in CASTERS:
   angle=Vector3(.04+.45*drive+.09*swing,.15,.07)
   size.y=clampf(grip.y, .93,1.13)
   angle.z+=.036*sin(actor.breath_time)
  elif role=="archer":
   angle=Vector3(.13,.46,.18)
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
  equipment[i].transform=Transform3D(Basis.from_euler(angle).scaled_local(size),grip)

func dress(world,team,target):
 var surfaces=target.mesh.get_surface_count()
 for i in surfaces:
  var source=target.mesh.surface_get_material(i)
  var key=source.get_instance_id()*2+team
  if not world.champion_materials.has(key):
   world.champion_materials[key]=finish(world,team,source)
  var material=world.champion_materials[key]
  if surfaces==1: target.material_override=material
  else: target.set_surface_override_material(i,material)

func finish(world,team,source):
 var material=ShaderMaterial.new()
 material.shader=preload("res://champion.gdshader")
 material.set_shader_parameter("dye",source.albedo_texture)
 material.set_shader_parameter("tooling",source.normal_texture)
 material.set_shader_parameter("finish",source.metallic_texture)
 material.set_shader_parameter("ember",team==1)
 var valley=world.kit.warrior0.surface_get_material(0)
 for slot in ["vault","skyline"]:
  material.set_shader_parameter(slot,valley.get_shader_parameter(slot))
 return material
