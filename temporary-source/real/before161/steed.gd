extends Node3D

var rig:Skeleton3D
var body:MeshInstance3D
var bounce=0.
var joints={}
var planted=[]
var stride_weight=0.
var rest_key=[]
var rest_legs=[]
var rest_feet=[]
var lead=0.
var hooves=PackedInt32Array()
var rear_pivot=Vector3.ZERO
var fore_pair=Vector3.ZERO
var rise=0.
# Six low points around each visible hoof in the horse mesh rest frame.
# The rear shoes are offset laterally and all four toes project forward.
const SOLES=[
 [Vector3(.073,-.096,.019),Vector3(.038,-.094,.112),Vector3(-.038,-.095,.109),
  Vector3(-.077,-.093,.009),Vector3(-.048,-.091,-.037),Vector3(.053,-.092,-.032)],
 [Vector3(.096,-.119,.045),Vector3(.098,-.111,.062),Vector3(-.020,-.116,.123),
  Vector3(-.057,-.115,.042),Vector3(-.026,-.113,-.018),Vector3(.061,-.115,-.027)],
 [Vector3(.068,-.097,.033),Vector3(.022,-.089,.114),Vector3(-.048,-.095,.096),
  Vector3(-.076,-.090,.051),Vector3(-.054,-.087,-.042),Vector3(.051,-.092,-.034)],
 [Vector3(.050,-.120,.071),Vector3(.004,-.115,.133),Vector3(-.051,-.121,.124),
  Vector3(-.094,-.120,.061),Vector3(-.057,-.112,-.037),Vector3(.016,-.110,-.028)]
]
var sole_frames=[]


func build(scene,identity=0):
 # Keep the same resting foreleg forward for the lifetime of the mount.
 lead=sin(identity*2.39+.4)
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
 for foot in hooves:
  sole_frames.append((local*rig.get_bone_global_rest(foot)).basis.inverse())
 rear_pivot.y=0.
 fore_pair.y=0.

func bend(key,angle,axis=Vector3.RIGHT):
 var id=joints[key]
 var local=rig.get_bone_global_rest(id).basis.inverse()*axis
 var rest=rig.get_bone_rest(id).basis.get_rotation_quaternion()
 rig.set_bone_pose_rotation(id,rest*Quaternion(local.normalized(),angle))

func shoe_rotation(contact,up,load_weight):
 var normal=Vector3.ZERO
 for j in 6:
  normal+=(contact[(j+1)%6]-contact[0]).cross(contact[j]-contact[0])
 if normal.y<0.: normal=-normal
 if normal.length_squared()<.0000001: normal=Vector3.UP
 var turn=Quaternion(up,normal.normalized())
 return Quaternion.IDENTITY.slerp(turn,load_weight*minf(1.,.56/maxf(.001,turn.get_angle())))

# Translate the lower leg in its parent's coordinates. Use the point
# directly below each animated foot on the saddle's tangent plane, so
# swing height and body bounce survive the terrain correction.
func plant(actor,terrain):
 # At rest only the head, neck and tail animate. Reuse the local leg
 # poses until the rider moves or a summit changes position or detail.
 var still=stride_weight==0. and rise==0.
 if still:
  var key=[actor.global_transform,lead,terrain.show_fragments,terrain.support_mesh]
  for crown in terrain.crowns:
   if crown.has("summit"): key.append(crown.summit.p)
  if key==rest_key:
   for i in 4:
    var leg=rest_legs[i]
    rig.set_bone_pose_position(leg[0],leg[1])
    rig.set_bone_pose_rotation(hooves[i],rest_feet[i])
    planted.append(leg[0])
   return
  rest_key=key
  rest_legs.clear()
  rest_feet.clear()
 elif rest_key: rest_key.clear()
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
   var adjustment=Vector3.ZERO
   var gap=terrain.support(Vector2(point.x,point.z))+clearance-point.y
   # Align loaded hooves with the local grade. Leave the swing and rear
   # animation alone, and limit flexion at the edge of a sharp slab.
   var load_weight=1.-smoothstep(.14,.31,sole.y)
   if load_weight>.01:
    var shoe=hooves.find(foot)
    var frame=rig.global_basis*rig.get_bone_global_pose(foot).basis*sole_frames[shoe]
    var contact=PackedVector3Array()
    for corner in SOLES[shoe]:
     var sample_point=point+frame*corner
     sample_point.y=terrain.support(Vector2(sample_point.x,sample_point.z))
     contact.append(sample_point)
    var flex=shoe_rotation(contact,actor.global_basis.y.normalized(),load_weight)
    # Lift the leg to the highest support under the tilted shoe. Keep
    # swing clearance and bound the change as the toe crosses an edge.
    var required=-INF
    for j in 6:
     var projected=point+flex*(frame*SOLES[shoe][j])
     # The toe moves sideways during flexion. Query its final footprint
     # when it has moved far enough to cross a stone edge.
     var site=Vector2(projected.x,projected.z)
     var offset=site-Vector2(contact[j].x,contact[j].z)
     var floor_y=terrain.support(site) if offset.length_squared()>.000025 else contact[j].y
     required=maxf(required,floor_y-projected.y)
    # On a very uneven lip a single toe can overhang a much higher
    # shelf. Seek nearby support for the whole hoof before raising it.
    var limit=.048*actor.scale.y
    var reach=.36*actor.scale.y
    var excess=required-minf(gap,reach-limit)
    if excess>limit and load_weight>.95 and stride_weight<.65:
     # If the leg is already fully flexed, search for a lower foothold
     # even when the shoe would otherwise lie flat against the rock.
     var radius=minf(.092*actor.scale.y,1.35*(excess-limit))*(1.-smoothstep(.0,.65,stride_weight))
     for candidate in 24:
      # Spend extra samples only when a toe still crosses a ledge.
      if candidate==8:
       if excess<=limit+.012*actor.scale.y: break
       radius=minf(.15*actor.scale.y,radius*1.9)
      if candidate==16:
       if excess<=limit+.02*actor.scale.y: break
       radius*=.41
      var angle=actor.rotation.y+candidate*2.39996
      var offset=Vector3(sin(angle),0.,cos(angle))*radius
      var pivot=point+offset
      var base=terrain.support(Vector2(pivot.x,pivot.z))+clearance-point.y
      if base<-.28*actor.scale.y or base>reach: continue
      var top=base
      for corner in SOLES[shoe]:
       var toe=pivot+flex*(frame*corner)
       top=maxf(top,terrain.support(Vector2(toe.x,toe.z))-toe.y)
       if top-base>=excess: break
      if top-base<excess and top<=reach:
       excess=top-base
       adjustment=offset
       gap=base
       required=top
       if excess<=limit: break
     # A neighbouring foothold can face a different way. Refit the
     # shoe on its new support and reject the tilt if it lifts the heel.
     if adjustment!=Vector3.ZERO and excess>limit:
      var pivot=point+adjustment
      for j in 6:
       var edge=pivot+flex*(frame*SOLES[shoe][j])
       edge.y=terrain.support(Vector2(edge.x,edge.z))
       contact[j]=edge
      var aligned=shoe_rotation(contact,actor.global_basis.y.normalized(),load_weight)
      var top=gap
      for corner in SOLES[shoe]:
       var toe=pivot+aligned*(frame*corner)
       top=maxf(top,terrain.support(Vector2(toe.x,toe.z))-toe.y)
       if top>=required: break
      if top<required:
       flex=aligned
       required=top
    # Straightening the legs on a slope can lift a resting heel off
    # the ground. Settle onto the measured shoe, preserving toe-off.
    var settle=.12*actor.scale.y*(1.-smoothstep(.0,.24,stride_weight))*(1.-rise)
    gap+=clampf(required-gap,-settle,limit)*load_weight
    frame=rig.global_basis*rig.get_bone_global_pose(rig.get_bone_parent(foot)).basis
    var axes=frame.orthonormalized().get_rotation_quaternion()
    var orientation=axes.inverse()*flex*axes*rig.get_bone_pose_rotation(foot)
    rig.set_bone_pose_rotation(foot,orientation.normalized())
   var lift=clampf(gap,-.28*actor.scale.y,.36*actor.scale.y)
   var parent=rig.global_transform*rig.get_bone_global_pose(rig.get_bone_parent(leg))
   var shift=parent.basis.inverse()*(Vector3.UP*lift+adjustment)
   rig.set_bone_pose_position(leg,rig.get_bone_rest(leg).origin+shift)
   planted.append(leg)
   if still: rest_legs.append([leg,rig.get_bone_pose_position(leg)])
 if still:
  for foot in hooves: rest_feet.append(rig.get_bone_pose_rotation(foot))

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
 stride_weight=0. if actor.pace<.00001 else actor.pace
 var pace=stride_weight*(1.-actor.buckle)
 bounce=.041*pace*cos(phase*2.)
 # A heavy hit transfers weight onto the rear pair. Keep the pivot on
 # the ground through the rise, then resume the uninterrupted gait.
 var force=smoothstep(.71,1.4,actor.impact_strength)
 rise=force*smoothstep(.006,.151,actor.hit_time)*(1.-smoothstep(.29,.63,actor.hit_time))*(1.-.13*pace)
 rise=maxf(rise,.96*actor.buckle)
 rotation.x=(.74+.14*actor.shock)*rise*signf(rear_pivot.z-fore_pair.z)
 position=rear_pivot-basis*rear_pivot+Vector3.UP*bounce*.54
 # Follow the gaze with the poll, then let the base of the neck turn.
 var rest=(1.-pace)*(1.-rise)*(1.-actor.action)*(1.-actor.recovery_step)
 # On an incline bring the supporting legs back under the barrel,
 # then counter-rotate each shoe to keep the sole on the local grade.
 # The planted pose cache depends on pitch, stride and rise only.
 var brace=actor.rotation.x*(1.-pace)*(1.-rise)
 var plumb=.29*brace
 var watch=rest*sin(actor.breath_time*.32+lead)
 var nod=rest*(.084+.21*sin(actor.breath_time*.51+lead))
 bend("neck_01",-.25*impact+.065*pace*sin(phase*2.)+.027*sin(actor.breath_time)+nod-.42*brace)
 swivel("neck_01",.26*watch)
 bend("head",.13*impact-.04*pace*sin(phase*2.)+.021*sin(actor.breath_time*.7)-nod*.45)
 swivel("head",.34*watch+.1*rest*sin(actor.breath_time))
 var swish=.19*rest*lead+.12*sin(actor.breath_time)+.055*pace*sin(phase-.47)
 bend("tail1",swish,Vector3.BACK)
 bend("tail2",-.23*pace+.066*sin(actor.breath_time-.52)+.046*pace*cos(phase-.84))
 for side in [".L",".R"]:
  var cycle=phase+(PI if side==".L" else 0.)
  var travel=.43*pace*sin(cycle)*(1.-rise)
  travel+=.105*lead*(1.-smoothstep(.0,.7,pace))*(1.-rise)*(1. if side==".L" else -1.)
  var front=maxf(0.,cos(cycle))*pace+rise*(.8 if side==".L" else .62)
  var rear=maxf(0.,-cos(cycle))*pace
  bend("clavicle"+side,-.31*travel)
  bend("frontUpr"+side,-.69*travel-.39*front-plumb)
  bend("frontLeg"+side+"_03",.86*front)
  bend("frontFoot"+side,travel-.47*front+plumb)
  bend("rearUpr"+side,travel-.49*rear-plumb)
  bend("rearLwr"+side,.93*rear)
  bend("rearHorselink"+side,-.54*rear)
  bend("rearFoot"+side,-travel+.10*rear+plumb)

func swivel(key,angle):
 var id=joints[key]
 var axis=rig.get_bone_global_rest(id).basis.inverse()*Vector3.UP
 rig.set_bone_pose_rotation(id,rig.get_bone_pose_rotation(id)*Quaternion(axis.normalized(),angle))
