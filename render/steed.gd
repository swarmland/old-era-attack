extends Node3D

var rig:Skeleton3D
var body:MeshInstance3D
var bounce=0.
var joints={}
var planted=[]
var stride_weight=0.
var rest_key=[]
var rest_legs=[]
var rest_rotations=[]
var lead=0.
var hooves=PackedInt32Array()
var hinges=PackedInt32Array()
var rear_pivot=Vector3.ZERO
var fore_pair=Vector3.ZERO
var rise=0.
# Outline points around each visible hoof in the horse mesh rest frame.
# The rear shoes are offset laterally and all four toes project forward.
const SOLES=[
 [Vector3(.073,-.096,.019),Vector3(.065,-.099,.076),Vector3(.038,-.094,.112),Vector3(-.038,-.095,.109),
  Vector3(-.077,-.093,.009),Vector3(-.048,-.091,-.037),Vector3(.053,-.092,-.032)],
 [Vector3(.096,-.119,.045),Vector3(.098,-.111,.062),Vector3(-.020,-.116,.123),
  Vector3(-.057,-.115,.042),Vector3(-.026,-.113,-.018),Vector3(.061,-.115,-.027)],
 [Vector3(.068,-.097,.033),Vector3(.022,-.089,.114),Vector3(-.048,-.095,.096),
  Vector3(-.076,-.090,.051),Vector3(-.054,-.087,-.042),Vector3(.051,-.092,-.034)],
 [Vector3(.050,-.120,.071),Vector3(.004,-.115,.133),Vector3(-.051,-.121,.124),
  Vector3(-.094,-.120,.061),Vector3(-.093,-.116,.012),Vector3(-.057,-.112,-.037),Vector3(.016,-.110,-.028)]
]
var rest_shoes=PackedVector3Array()
var sole_frames=[]
var sole_normals=PackedVector3Array()
var planted_mask=0
var anchors=PackedVector3Array([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])
var sole_centres=PackedVector3Array()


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
  hinges.append(joints["frontLeg"+side+"_03"])
  hinges.append(joints["rearHorselink"+side])
  hooves.append(joints["frontFoot"+side])
  hooves.append(joints["rearFoot"+side])
  rear_pivot+=.5*(local*rig.get_bone_global_rest(joints["rearFoot"+side]).origin)
  fore_pair+=.5*(local*rig.get_bone_global_rest(joints["frontFoot"+side]).origin)
 for outline in SOLES:
  var centre=Vector3.ZERO
  for vertex in outline: centre+=vertex
  sole_centres.append(centre/outline.size())
  sole_normals.append(sole_normal(outline))
 for foot in hooves:
  var shoe=local*rig.get_bone_global_rest(foot)
  rest_shoes.append(shoe.origin+sole_centres[rest_shoes.size()])
  sole_frames.append(shoe.basis.inverse())
 rear_pivot.y=0.
 fore_pair.y=0.

func sole_centre(frame:Transform3D,i:int) -> Vector3:
 var joint=frame*rig.get_bone_global_pose(hooves[i])
 return joint.origin+joint.basis*(sole_frames[i]*sole_centres[i])

func bend(key,angle,axis=Vector3.RIGHT):
 var id=joints[key]
 var local=rig.get_bone_global_rest(id).basis.inverse()*axis
 var rest=rig.get_bone_rest(id).basis.get_rotation_quaternion()
 rig.set_bone_pose_rotation(id,rest*Quaternion(local.normalized(),angle))

func sole_normal(contact):
 var normal=Vector3.ZERO
 for j in contact.size():
  normal+=(contact[(j+1)%contact.size()]-contact[0]).cross(contact[j]-contact[0])
 if normal.y<0.: normal=-normal
 if normal.length_squared()<.0000001: normal=Vector3.UP
 return normal.normalized()

func shoe_rotation(contact,up,load_weight):
 var turn=Quaternion(up,sole_normal(contact))
 return Quaternion.IDENTITY.slerp(turn,load_weight*minf(1.,.56/maxf(.001,turn.get_angle())))

# Rotate in skeleton space and preserve the authored twist.
func turn_joint(joint,turn):
 var parent=rig.get_bone_global_pose(rig.get_bone_parent(joint)).basis.orthonormalized().get_rotation_quaternion()
 var delta=parent.inverse()*turn*parent
 rig.set_bone_pose_rotation(joint,(delta*rig.get_bone_pose_rotation(joint)).normalized())

# The carpus folds forward and the hock folds back. Solve for the
# triangle that reaches the shoe, keeping its existing contact angle.
# Limit flexion on tall rocks and take up residual travel at the hinge.
func fit_leg(leg,foot,front,shift,weight):
 var upper=rig.get_bone_parent(leg)
 var root=rig.get_bone_global_pose(upper).origin
 var knee=rig.get_bone_global_pose(leg).origin
 var toe=rig.get_bone_global_pose(foot).origin
 var target=toe+shift
 var axis=root.direction_to(target)
 var reach=root.distance_to(target)
 var thigh=knee-root
 var shank=toe-knee
 var along=(thigh.length_squared()-shank.length_squared()+reach*reach)/maxf(.001,2.*reach)
 var bend_dir=rig.global_basis.inverse()*global_basis.z
 var pole=bend_dir.slide(axis).normalized()*(1. if front else -1.)
 var flex=sqrt(maxf(0.,thigh.length_squared()-along*along))
 var aim=axis*along+pole*flex
 var turn=Quaternion(thigh.normalized(),aim.normalized())
 var angle=turn.get_angle()
 turn=Quaternion.IDENTITY.slerp(turn,weight*minf(1.,.43/maxf(.001,angle)))
 var lower=Quaternion(shank.normalized(),(target-root-turn*thigh).normalized())
 turn_joint(upper,turn)
 turn_joint(leg,lower*turn.inverse())
 turn_joint(foot,lower.inverse())
 return target-rig.get_bone_global_pose(foot).origin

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
    for j in 3:
     var pose=rest_rotations[i*3+j]
     rig.set_bone_pose_rotation(pose[0],pose[1])
    planted.append(leg[0])
   return
  rest_key=key
  rest_legs.clear()
  rest_rotations.clear()
 elif rest_key: rest_key.clear()
 var travel_limit=.36*actor.scale.y+preload("res://render/formation.gd").mount_compression(actor)
 # A rigid tilt swings the legs uphill relative to the shoulders.
 # Bring the stance back under the load before sampling each shoe.
 var downhill=actor.global_basis.y
 downhill.y=0.
 var stance=downhill*.135*(1.-stride_weight)*(1.-rise)
 var to_actor=actor.global_transform.affine_inverse()*rig.global_transform
 for side in [".L",".R"]:
  for front in [true,false]:
   var foot=joints[("frontFoot" if front else "rearFoot")+side]
   var leg=joints["frontLeg"+side+"_03" if front else "rearHorselink"+side]
   var sole=to_actor*rig.get_bone_global_pose(foot).origin
   var point=actor.global_transform*sole+stance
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
    # The ankle has already pitched through part of the stride. Fit
    # the bearing surface of this shoe, not the saddle's up vector.
    var contact=PackedVector3Array()
    for corner in SOLES[shoe]:
     var sample_point=point+frame*corner
     sample_point.y=terrain.support(Vector2(sample_point.x,sample_point.z))
     contact.append(sample_point)
    var up=(frame*sole_normals[shoe]).normalized()
    var flex=shoe_rotation(contact,up,load_weight)
    # Lift the leg to the highest support under the tilted shoe. Keep
    # swing clearance and bound the change as the toe crosses an edge.
    var required=-INF
    for j in contact.size():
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
    var reach=travel_limit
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
      for j in contact.size():
       var edge=pivot+flex*(frame*SOLES[shoe][j])
       edge.y=terrain.support(Vector2(edge.x,edge.z))
       contact[j]=edge
      var aligned=shoe_rotation(contact,up,load_weight)
      var top=gap
      for corner in SOLES[shoe]:
       var toe=pivot+aligned*(frame*corner)
       top=maxf(top,terrain.support(Vector2(toe.x,toe.z))-toe.y)
       if top>=required: break
      if top<required:
       flex=aligned
       required=top
    gap+=clampf(required-gap,0.,limit)*load_weight
    frame=rig.global_basis*rig.get_bone_global_pose(rig.get_bone_parent(foot)).basis
    var axes=frame.orthonormalized().get_rotation_quaternion()
    var orientation=axes.inverse()*flex*axes*rig.get_bone_pose_rotation(foot)
    rig.set_bone_pose_rotation(foot,orientation.normalized())
   var lift=clampf(gap,-.28*actor.scale.y,travel_limit)
   var upper=rig.get_bone_parent(leg)
   var shift=rig.global_basis.inverse()*(Vector3.UP*lift+adjustment+stance)
   var brace=(1.-stride_weight)*(1.-rise)*smoothstep(.003,.045,absf(lift)+stance.length())
   # At rest a loaded carpus stays straighter than the springy hock.
   if brace>.001: shift=fit_leg(leg,foot,front,shift,brace*(.31 if front else .54))
   var parent=rig.get_bone_global_pose(upper)
   rig.set_bone_pose_position(leg,rig.get_bone_pose_position(leg)+parent.basis.inverse()*shift)
   if not planted.has(leg): planted.append(leg)
   if still:
    rest_legs.append([leg,rig.get_bone_pose_position(leg)])
    for joint in [upper,leg,foot]: rest_rotations.append([joint,rig.get_bone_pose_rotation(joint)])

# Diagonal pairs share one beat of the trot. Use the animated bones for
# close mounts so a planted print follows the stride and turn together.
func landing(front,phase):
 var right=(sin(phase)>0.)==front
 return sole_centre(rig.global_transform,(2 if right else 0)+(0 if front else 1))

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
 var elapsed=actor.reaction_time()
 rise=force*smoothstep(.006,.151,elapsed)*(1.-smoothstep(.29,.63,elapsed))*(1.-.13*pace)
 rise=maxf(rise,.96*actor.buckle)
 rotation.x=(.74+.14*actor.shock)*rise*signf(rear_pivot.z-fore_pair.z)
 position=rear_pivot-basis*rear_pivot+Vector3.UP*bounce*.54
 # Follow the gaze with the poll, then let the base of the neck turn.
 # The action clock resets on the cue. Use the actual stroke so
 # the poll does not snap upright before the rider starts moving.
 var load_weight=maxf(actor.windup,maxf(actor.strike,actor.follow)) if actor.action>0. else 0.
 var rest=(1.-pace)*(1.-rise)*(1.-load_weight)*(1.-actor.recovery_step)
 # Let the neck counterbalance the barrel on an incline, fading
 # into the existing nod as the gait takes over.
 var brace=actor.rotation.x*(1.-pace)*(1.-rise)
 var watch=rest*sin(actor.breath_time*.32+lead)
 var nod=rest*(.084+.21*sin(actor.breath_time*.51+lead))
 if actor.action>0.: nod+=(.095*actor.strike+.078*actor.follow-.058*actor.windup)*(1.-rise)
 bend("neck_01",-.25*impact+.065*pace*sin(phase*2.)+.027*sin(actor.breath_time)+nod-.55*brace-.41*minf(brace,0.))
 swivel("neck_01",.26*watch+.12*load_weight*(1.-rise))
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
  bend("frontUpr"+side,-.69*travel-.39*front)
  bend("frontLeg"+side+"_03",.86*front)
  bend("frontFoot"+side,travel-.47*front)
  bend("rearUpr"+side,travel-.49*rear)
  bend("rearLwr"+side,.93*rear)
  bend("rearHorselink"+side,-.54*rear)
  bend("rearFoot"+side,-travel+.10*rear)

 # During the loaded part of a trot the hoof travels back at the
 # ground speed. The original swing arc still carries it forward.
 var loaded=smoothstep(.18,.72,pace)*(1.-rise)
 var pivot=smoothstep(.008,.075,absf(actor.turn))*(1.-rise)
 if pivot<=0. or loaded<=0.: planted_mask=0
 if loaded>0.:
  var frame=actor.global_transform.affine_inverse()*rig.global_transform
  for i in 4:
   var angle=wrapf(phase-(PI if i==1 or i==2 else 0.),-PI,PI)
   var distance=absf(angle)
   var foot=hooves[i]
   var centre=sole_centre(frame,i)
   var target=rest_shoes[i]
   target.z-=actor.TROT_LENGTH*angle/TAU
   var shift=Vector3.ZERO
   shift.z=clampf(target.z-centre.z,-.145,.145)*(1.-smoothstep(.82,1.57,distance))
   # Clear the surface during recovery, including when the authored
   # forefoot would brush the ground on its way forward.
   var arc=smoothstep(.88,1.67,distance)
   shift.y=lerpf(.006,maxf(.123,centre.y),arc)-centre.y
   # Clear the rock on tight turns. Carry each grounded shoe
   # through the arc relative to its last supported world position.
   if pivot>0.:
    shift.y+=.083*pivot*smoothstep(1.06,1.82,distance)
    var bit=1<<i
    var point=actor.global_transform*(centre+shift)
    if angle< -1.67 or angle>=2.34:
     planted_mask&=~bit
    elif not (planted_mask&bit) or point.distance_squared_to(anchors[i])>.81:
     anchors[i]=point
     planted_mask|=bit
    else:
     var offset=actor.global_basis.inverse()*(anchors[i]-point)
     offset.y=0.
     var correction=offset.limit_length(.162)
     var hold=1.-smoothstep(1.63,2.34,angle)
     shift+=correction*pivot*hold
     anchors[i]=point+actor.global_basis*correction
   if shift.length_squared()<.000001: continue
   shift=frame.basis.inverse()*(shift*loaded)
   var front=i%2==0
   var hinge=hinges[i]
   var residual=fit_leg(hinge,foot,front,shift,.51)
   var upper=rig.get_bone_global_pose(rig.get_bone_parent(hinge))
   rig.set_bone_pose_position(hinge,rig.get_bone_rest(hinge).origin+upper.basis.inverse()*residual)
   planted.append(hinge)

func swivel(key,angle):
 var id=joints[key]
 var axis=rig.get_bone_global_rest(id).basis.inverse()*Vector3.UP
 rig.set_bone_pose_rotation(id,rig.get_bone_pose_rotation(id)*Quaternion(axis.normalized(),angle))
