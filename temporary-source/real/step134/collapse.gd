extends RefCounted

# Capture the interrupted pose once. Sample absolute rotations from that pose,
# even for a long rescue wait or a client joining partway through a fall.
const JOINTS=["Hips","Spine","Spine2","Head","LeftArm","RightArm","LeftForeArm","RightForeArm",
 "LeftUpLeg","RightUpLeg","LeftLeg","RightLeg","LeftFoot","RightFoot","LeftToeBase","RightToeBase"]
const FOLD={"neck_01":-.41,"head":.38,"frontUpr":-.53,"frontLeg":.79,"rearUpr":.44,"rearHorselink":-.63}
var horse_start:Transform3D
var horse_joints={}
var rear_angle=0.
var initial={}
var props=[]
var origin:Transform3D
var size:Vector3
var facing:Basis
var hips:Vector3
var prone=false
var side=1.
var settled=false
var off_balance=0.

func _init(model,id):
 origin=model.transform
 size=origin.basis.get_scale()
 facing=origin.basis.orthonormalized()
 prone=model.rotation.x>1.
 side=1. if id%2 else -1.
 hips=model.rig.get_bone_pose_position(model.bones.Hips)
 for key in JOINTS:
  initial[key]=model.rig.get_bone_pose_rotation(model.bones[key])
 for prop in model.equipment: props.append(prop.transform)
 model.mesh.material_overlay=null
 if model.steed:
  var mount=model.steed
  horse_start=mount.transform
  var direction=signf(mount.rear_pivot.z-mount.fore_pair.z)
  rear_angle=direction*clampf(.76-direction*mount.rotation.x,0.,.62)
  mount.body.material_overlay=null
  for name in FOLD:
   for suffix in ([""] if name in ["head","neck_01"] else [".L",".R"]):
    var key=name+suffix+("_03" if name=="frontLeg" else "")
    var index=mount.joints[key]
    var start=mount.rig.get_bone_pose_rotation(index)
    mount.bend(key,FOLD[name])
    horse_joints[index]=[start,mount.rig.get_bone_pose_rotation(index),name.begins_with("front")]
    mount.rig.set_bone_pose_rotation(index,start)

# The knees fold under the chest before the barrel rolls onto its side.
# Release the rider to the opposite side of the saddle.
func unseat(mount,t):
 # Carry a stagger into the fall. Rotate about the existing hind contact
 # before the knees give way. Never add a second full rear to a rising horse.
 var recoil=smoothstep(0.,.156,t)*(1.-smoothstep(.184,.48,t))
 var tip=smoothstep(.17,.79,t)
 var buckle=smoothstep(.155,.57,t)
 var thump=sin(PI*clampf((t-.78)/.17,0.,1.))
 for id in horse_joints:
  var pair=horse_joints[id]
  mount.rig.set_bone_pose_rotation(id,pair[0].slerp(pair[1],maxf(buckle,.55*recoil) if pair[2] else buckle))
 var pivot=Vector3(0.,1.14,0.)
 var center=horse_start*pivot
 center.x+=side*.93*tip
 center.z+=.39*buckle
 center.y=lerpf(center.y,.30,tip)-.34*buckle*(1.-tip)+.028*thump
 var roll=Basis(Vector3.BACK,-side*(1.51*tip-.036*thump))
 # Roll over the shoulder first. Let the neck and head settle a
 # fraction later than the ribs instead of rotating as one solid piece.
 var settle=smoothstep(.57,.98,t)
 var basis=Basis(Vector3.RIGHT,-.036*settle)*roll*horse_start.basis.slerp(Basis.IDENTITY,buckle)
 mount.transform=Transform3D(basis,center-basis*pivot)
 if recoil>0.:
  var anchor=mount.transform*mount.rear_pivot
  var lift=Basis(Vector3.RIGHT,rear_angle*recoil)
  mount.transform=Transform3D(lift*mount.basis,anchor+lift*(mount.position-anchor))
  return Transform3D(lift,anchor-lift*anchor)
 return Transform3D.IDENTITY

func bend(model,key,angles,mix_amount):
 var bone=model.bones[key]
 model.rotate_joint(key,angles)
 var pose=model.rig.get_bone_pose_rotation(bone)
 model.rig.set_bone_pose_rotation(bone,initial[key].slerp(pose,mix_amount))

func apply(model,age):
 if settled: return
 var t=maxf(0.,age)
 var rise=unseat(model.steed,t) if model.steed else Transform3D.IDENTITY
 var fold=smoothstep(0.,.32,t)*(1.-smoothstep(.36,.84,t))
 var fall=smoothstep(.12,.82,t)
 # With one foot still in the air the torso tips immediately and the hips
 # travel backwards over the supporting heel. Preserve the starting pose.
 var topple=smoothstep(0.,.48,t)
 if not model.steed and model.role in ["soldier","archer"]:
  fall=lerpf(fall,topple,.64)
 fall=lerpf(fall,topple,off_balance)
 # A foot soldier reacts through the shoulders first. Keep this separate
 # from the slower hip rotation so the feet remain under the body.
 var jolt=0. if model.steed or prone else smoothstep(0.,.115,t)*(1.-smoothstep(.13,.38,t))
 # During a fall the free arm leads the hips. A mounted rider
 # reaches away from the rising shoulder before leaving the saddle.
 var brace=0.
 if not prone and model.role in ["soldier","archer"]:
  brace=smoothstep(.012,.135,t)*(1.-smoothstep(.21,.48,t))
 var loose=smoothstep(.08,.54,t)
 var contact=sin(PI*clampf((t-.81)/.19,0.,1.))
 var twist=side*(.21*fold+.09*fall)
 var lean=-1.57*fall-.07*fold+.05*contact
 if prone:
  lean=1.57*fall
  fold=0.
 var pivot=origin*hips
 var rest=model.rig.get_bone_rest(model.bones.Hips).origin
 var center=hips.lerp(rest,loose)
 model.rig.set_bone_pose_position(model.bones.Hips,center)
 var height=lerpf(pivot.y,.205*size.y,fall)+size.y*(.03*contact-.18*fold)
 if prone: height=lerpf(pivot.y,.18*size.y,loose)
 var roll=.04*side+.19*side*fold
 # Spherical interpolation accepts rotations only. Guardians carry their height in this basis.
 var basis=facing.slerp(Basis.from_euler(Vector3(lean,twist,roll)),smoothstep(0.,.26,t)).scaled_local(size)
 model.transform=Transform3D(basis,Vector3(pivot.x+.09*size.x*side*fall,height,pivot.z-.16*size.z*fold)-basis*center)
 var slide=.71*off_balance*smoothstep(.0,.45,t)
 model.position.z-=slide
 if model.steed:
  model.transform=rise*model.transform
  # Keep the first lift coupled to the saddle. Once the rider slips,
  # travel across the shoulder and start descending before the roll.
  var slip=smoothstep(.145,.398,t)
  model.position.x-=side*(1.34*slip+.37*brace)
  model.position.y-=.25*slip*(1.-smoothstep(.36,.61,t))
  model.position.y+=.115*brace
  model.position.z+=1.08*smoothstep(.08,.85,t)
 bend(model,"Hips",Vector3.ZERO,loose)
 bend(model,"Spine",Vector3(.26*fold-.32*jolt,twist*.35+.27*side*jolt,.05*side),maxf(loose,jolt))
 bend(model,"Spine2",Vector3(.17*fold-.16*jolt,0.,-.1*side*(fold+jolt)),maxf(loose,jolt))
 bend(model,"Head",Vector3(.17*fold+.09*contact+.22*jolt,side*.42,.09),maxf(smoothstep(.06,.68,t),jolt))
 for i in 2:
  var limb="Left" if i==0 else "Right"
  var s=1.-2.*i
  var knee=(.85+.23*s*side)*fold+(.17 if s==side else .046)*fall
  var heel=0. if prone else .105*fall
  bend(model,limb+"UpLeg",Vector3(heel-knee,.08*s,s*.14*fall),loose)
  bend(model,limb+"Leg",Vector3(1.7*knee,0.,0.),loose)
  bend(model,limb+"Foot",Vector3(.23*fall,0.,.12*s),loose)
  bend(model,limb+"ToeBase",Vector3.ZERO,loose)
  bend(model,limb+"Arm",Vector3(-.24*fold,.1*s,-s*(.39+.28*fold+.14*s*side)),loose)
  bend(model,limb+"ForeArm",Vector3(-.65*fold-.09,.12*s,0.),smoothstep(.08,.72,t))
  if brace>0.:
   var reach=brace*(1. if s==side else .56)
   model.blend_joint(limb+"Arm",Vector3(-.31,-s*.22,-s*1.48),reach)
   model.blend_joint(limb+"ForeArm",Vector3(-.37,s*.15,0.),reach)
 # Boots touch before the hips. Slow the descent at the
 # first contact, letting the knees fold and the back finish the roll.
 if not prone and model.role in ["soldier","archer"] and t>0.:
  var lift=0.
  for joint in ["LeftToeBase","RightToeBase","LeftFoot","RightFoot"]:
   var point=model.transform*model.rig.get_bone_global_pose(model.bones[joint]).origin
   # As the boots roll onto their sides the heel no longer supports the ankle.
   var sole=.045 if joint.ends_with("ToeBase") else lerpf(.079,.054,fall)
   lift=maxf(lift,sole-point.y)
  model.position.y+=lift*smoothstep(.0,.08,t)
 # Release carried props beside the body in the actor's level coordinate system.
 for i in props.size():
  var start=rise*origin*props[i]
  var landing=Vector3(-.58 if i==0 else .62,.09,.11-slide)
  if model.steed:
   landing.x-=side*1.34
   landing.z+=.93
   landing.y=.18 if i==1 else .11
  var flat=Basis(Vector3.UP,.3*side)*Basis(Vector3.RIGHT,0. if model.role=="shooter" else PI*.5)
  if model.role=="shooter": flat*=Basis(Vector3.BACK,PI*.5)
  var end=Transform3D(flat.scaled_local(start.basis.get_scale()),landing)
  var release=smoothstep(.08,.62,t)
  model.equipment[i].transform=model.transform.affine_inverse()*start.interpolate_with(end,release)
 settled=t>=1.
