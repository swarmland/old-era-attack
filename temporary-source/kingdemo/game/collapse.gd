extends RefCounted

# Capture the interrupted pose once. Sample absolute rotations from that pose,
# even for a long rescue wait or a client joining partway through a fall.
const JOINTS=["Hips","Spine","Spine2","Head","LeftArm","RightArm","LeftForeArm","RightForeArm",
 "LeftUpLeg","RightUpLeg","LeftLeg","RightLeg","LeftFoot","RightFoot","LeftToeBase","RightToeBase"]
var initial={}
var props=[]
var origin:Transform3D
var size:Vector3
var facing:Basis
var hips:Vector3
var prone=false
var side=1.
var settled=false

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

func bend(model,key,angles,mix_amount):
 var bone=model.bones[key]
 model.rotate_joint(key,angles)
 var pose=model.rig.get_bone_pose_rotation(bone)
 model.rig.set_bone_pose_rotation(bone,initial[key].slerp(pose,mix_amount))

func apply(model,age):
 if settled: return
 var t=maxf(0.,age)
 var fold=smoothstep(0.,.32,t)*(1.-smoothstep(.36,.84,t))
 var fall=smoothstep(.12,.82,t)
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
 bend(model,"Hips",Vector3.ZERO,loose)
 bend(model,"Spine",Vector3(.26*fold,twist*.35,.05*side),loose)
 bend(model,"Spine2",Vector3(.17*fold,0.,-.1*side*fold),loose)
 bend(model,"Head",Vector3(.17*fold+.09*contact,side*.42,.09),smoothstep(.06,.68,t))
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
 # Release carried props beside the body in the actor's level coordinate system.
 for i in props.size():
  var start=origin*props[i]
  var landing=Vector3(-.58 if i==0 else .62,.09,.11)
  var flat=Basis(Vector3.UP,.3*side)*Basis(Vector3.RIGHT,0. if model.role=="shooter" else PI*.5)
  if model.role=="shooter": flat*=Basis(Vector3.BACK,PI*.5)
  var end=Transform3D(flat.scaled_local(start.basis.get_scale()),landing)
  var release=smoothstep(.08,.62,t)
  model.equipment[i].transform=model.transform.affine_inverse()*start.interpolate_with(end,release)
 settled=t>=1.
