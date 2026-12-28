extends Node3D

var rig:Skeleton3D
var body:MeshInstance3D
var bounce=0.
var joints={}
var planted=[]
var hooves=PackedInt32Array()
var rear_pivot=Vector3.ZERO
var fore_pair=Vector3.ZERO
var rise=0.

func build(scene):
 add_child(scene)
 rig=scene.find_children("*","Skeleton3D",true,false)[0]
 body=scene.find_children("*","MeshInstance3D",true,false)[0]
 for i in rig.get_bone_count():
  joints[rig.get_bone_name(i)]=i
 var local=Transform3D.IDENTITY
 var part=rig
 while part!=self:
  local=part.transform*local
  part=part.get_parent()
 for side in [".L",".R"]:
  hooves.append(joints["frontFoot"+side])
  hooves.append(joints["rearFoot"+side])
  rear_pivot+=.5*(local*rig.get_bone_global_rest(joints["rearFoot"+side]).origin)
  fore_pair+=.5*(local*rig.get_bone_global_rest(joints["frontFoot"+side]).origin)
 rear_pivot.y=0.
 fore_pair.y=0.

func bend(key,angle,axis=Vector3.RIGHT):
 var id=joints[key]
 var local=rig.get_bone_global_rest(id).basis.inverse()*axis
 var rest=rig.get_bone_rest(id).basis.get_rotation_quaternion()
 rig.set_bone_pose_rotation(id,rest*Quaternion(local.normalized(),angle))

# Translate the lower leg in its parent's coordinates. Use the point
# directly below each animated foot on the saddle's tangent plane, so
# swing height and body bounce survive the terrain correction.
func plant(actor,terrain):
 var to_actor=actor.global_transform.affine_inverse()*rig.global_transform
 for side in [".L",".R"]:
  for front in [true,false]:
   var foot=joints[("frontFoot" if front else "rearFoot")+side]
   var leg=joints["frontLeg"+side+"_03" if front else "rearHorselink"+side]
   var sole=to_actor*rig.get_bone_global_pose(foot).origin
   var point=actor.global_transform*sole
   # Sample directly below the animated hoof. Projecting the local foot
   # onto the tilted plane first shifts it sideways on a steep slope.
   var clearance=sole.y*actor.scale.y
   var gap=terrain.support(Vector2(point.x,point.z))+clearance-point.y
   var lift=clampf(gap,-.28*actor.scale.y,.36*actor.scale.y)
   var parent=rig.global_transform*rig.get_bone_global_pose(rig.get_bone_parent(leg))
   var shift=parent.basis.inverse()*(Vector3.UP*lift)
   rig.set_bone_pose_position(leg,rig.get_bone_rest(leg).origin+shift)
   planted.append(leg)
   # Align loaded hooves with the local grade. Leave the swing and rear
   # animation alone, and limit flexion at the edge of a sharp slab.
   var load_weight=1.-smoothstep(.14,.31,sole.y)
   if load_weight>.01:
    var p=Vector2(point.x,point.z)
    var dx=Vector2(.115,0.)
    var dz=Vector2(0.,.115)
    var normal=Vector3(terrain.support(p-dx)-terrain.support(p+dx),.23,terrain.support(p-dz)-terrain.support(p+dz))
    var turn=Quaternion(actor.global_basis.y.normalized(),normal.normalized())
    var flex=Quaternion.IDENTITY.slerp(turn,load_weight*minf(1.,.38/maxf(.001,turn.get_angle())))
    var frame=rig.global_basis*rig.get_bone_global_pose(rig.get_bone_parent(foot)).basis
    var axes=frame.orthonormalized().get_rotation_quaternion()
    var orientation=axes.inverse()*flex*axes*rig.get_bone_pose_rotation(foot)
    rig.set_bone_pose_rotation(foot,orientation.normalized())

# Diagonal pairs share one beat of the trot. Use the animated bones for
# close mounts so a planted print follows the stride and turn together.
func landing(front,phase):
 var right=(sin(phase)>0.)==front
 var foot=hooves[(2 if right else 0)+(0 if front else 1)]
 return rig.global_transform*rig.get_bone_global_pose(foot).origin

func trot(actor,overlay,impact=0.):
 for leg in planted: rig.set_bone_pose_position(leg,rig.get_bone_rest(leg).origin)
 planted.clear()
 body.material_overlay=overlay
 var phase=actor.phase
 var pace=actor.pace*(1.-actor.buckle)
 bounce=.041*pace*cos(phase*2.)
 # A heavy hit transfers weight onto the rear pair. Keep the pivot on
 # the ground through the rise, then resume the uninterrupted gait.
 var force=smoothstep(.71,1.4,actor.impact_strength)
 rise=force*smoothstep(.006,.151,actor.hit_time)*(1.-smoothstep(.29,.63,actor.hit_time))*(1.-.13*pace)
 rise=maxf(rise,.96*actor.buckle)
 rotation.x=(.74+.14*actor.shock)*rise*signf(rear_pivot.z-fore_pair.z)
 position=rear_pivot-basis*rear_pivot+Vector3.UP*bounce*.54
 bend("neck_01",-.25*impact+.065*pace*sin(phase*2.)+.027*sin(actor.breath_time))
 bend("head",.13*impact-.04*pace*sin(phase*2.)+.021*sin(actor.breath_time*.7))
 var swish=.12*sin(actor.breath_time)+.055*pace*sin(phase-.47)
 bend("tail1",swish,Vector3.BACK)
 bend("tail2",-.23*pace+.066*sin(actor.breath_time-.52)+.046*pace*cos(phase-.84))
 for side in [".L",".R"]:
  var cycle=phase+(PI if side==".L" else 0.)
  var travel=.43*pace*sin(cycle)*(1.-rise)
  var front=maxf(0.,cos(cycle))*pace+rise*(.8 if side==".L" else .62)
  var rear=maxf(0.,-cos(cycle))*pace
  bend("clavicle"+side,-.31*travel)
  bend("frontUpr"+side,-.69*travel-.39*front)
  bend("frontLeg"+side+"_03",.86*front)
  bend("frontFoot"+side,travel-.47*front)
  bend("rearUpr"+side,travel-.49*rear)
  bend("rearLwr"+side,.93*rear)
  bend("rearHorselink"+side,-.54*rear)
  bend("rearFoot"+side,-travel+.10*rear)
