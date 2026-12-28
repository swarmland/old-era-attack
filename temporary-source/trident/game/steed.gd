extends Node3D

var rig:Skeleton3D
var body:MeshInstance3D
var bounce=0.
var joints={}

func build(scene):
 add_child(scene)
 rig=scene.find_children("*","Skeleton3D",true,false)[0]
 body=scene.find_children("*","MeshInstance3D",true,false)[0]
 for i in rig.get_bone_count():
  joints[rig.get_bone_name(i)]=i

func bend(key,angle,axis=Vector3.RIGHT):
 var id=joints[key]
 var local=rig.get_bone_global_rest(id).basis.inverse()*axis
 var rest=rig.get_bone_rest(id).basis.get_rotation_quaternion()
 rig.set_bone_pose_rotation(id,rest*Quaternion(local.normalized(),angle))

func trot(actor,overlay):
 body.material_overlay=overlay
 var phase=actor.phase
 var pace=actor.pace
 bounce=.041*pace*cos(phase*2.)
 position.y=bounce*.54
 bend("neck_01",.065*pace*sin(phase*2.)+.027*sin(actor.breath_time))
 bend("head",-.04*pace*sin(phase*2.)+.021*sin(actor.breath_time*.7))
 var swish=.12*sin(actor.breath_time)+.055*pace*sin(phase-.47)
 bend("tail1",swish,Vector3.BACK)
 bend("tail2",-.23*pace+.066*sin(actor.breath_time-.52)+.046*pace*cos(phase-.84))
 for side in [".L",".R"]:
  var cycle=phase+(PI if side==".L" else 0.)
  var travel=.43*pace*sin(cycle)
  var front=maxf(0.,cos(cycle))*pace
  var rear=maxf(0.,-cos(cycle))*pace
  bend("clavicle"+side,-.31*travel)
  bend("frontUpr"+side,-.69*travel-.39*front)
  bend("frontLeg"+side+"_03",.86*front)
  bend("frontFoot"+side,travel-.47*front)
  bend("rearUpr"+side,travel-.49*rear)
  bend("rearLwr"+side,.93*rear)
  bend("rearHorselink"+side,-.54*rear)
  bend("rearFoot"+side,-travel+.10*rear)
