extends Node3D

# All motion is local to the renderer. Keep the root at ground level for
# selection, shadows and the guardian's orbit.
var torso=Node3D.new()
var legs=[]
var arms=[]
var knees=[]
var hind=[]
var body:MeshInstance3D
var phase=0.
var pace=0.
var travel=Vector3.ZERO
var action=0.
var previous_wait=0.
var previous_swing=0.
var breath_time=0.
var cooldowns=[]

func assemble(world,key,id):
 phase=id*2.4
 breath_time=id*1.7
 add_child(torso)
 torso.position.y=.879
 body=world.mesh_node(world.kit[key],Vector3.DOWN*.879,torso)
 for side in [-1,1]:
  var hip=Node3D.new()
  add_child(hip)
  var mounted=world.kit.has(key+str(side*6))
  hip.position=Vector3(0,1.06,.628) if mounted else Vector3.UP*.864
  world.mesh_node(world.kit[key+str(side)],-hip.position,hip)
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
   world.mesh_node(world.kit[key+str(side*5)],Vector3.DOWN*.506,knee)
   knees.append(knee)
  legs.append(hip)
  if not world.kit.has(key+str(side*2)): continue
  var shoulder=Node3D.new()
  torso.add_child(shoulder)
  var pivot=Vector3(.239*side,1.37,0)
  shoulder.position=pivot-Vector3.UP*.879
  world.mesh_node(world.kit[key+str(side*2)],-pivot,shoulder)
  arms.append(shoulder)

func pose(unit,delta_pos:Vector3,dt:float,overlay):
 var stride_scale=maxf(.65,scale.y)
 var distance=delta_pos.length()/stride_scale
 var blend=1.-exp(-13.*dt)
 var speed=distance/maxf(.001,dt)
 var local=Basis(Vector3.UP,-rotation.y)*delta_pos
 travel=travel.lerp(local.normalized() if speed>.14 else Vector3.ZERO,blend)
 pace=lerpf(pace,clampf(speed*.35,0.,1.),blend)
 var last_step=floori(phase/PI)
 phase+=minf(distance*2.95,dt*18.)
 breath_time+=dt*2.35
 var step=sin(phase)
 var swing=unit.get("swing_until",0.)
 var acting=unit.wait>previous_wait+.035 or swing>previous_swing
 if unit.has("cd") and not arms.is_empty():
  for i in cooldowns.size():
   if unit.cd[i]>cooldowns[i]+.05: acting=true
  cooldowns=unit.cd.duplicate()
 previous_wait=unit.wait
 previous_swing=swing
 action=1. if acting else maxf(0.,action-dt*3.25)
 var thrust=sin(PI*action)*(.65+.55*action)
 var duck=unit.get("duck",0.)
 var air=unit.get("lift",0.)/stride_scale
 var lift=.055*step*step*pace+air-duck*.37
 var breath=sin(breath_time)*.013*(1.-pace)
 torso.position=Vector3(.034*step*pace,.879+lift+breath,thrust*.072)
 torso.rotation=Vector3(.105*travel.z+.17*thrust-.12*unit.hit/.13,
  -.13*step*travel.z+.32*thrust,-.047*step*pace-.08*travel.x)
 body.material_overlay=overlay
 for i in 2:
  var sign_side=2*i-1
  var forward=step*sign_side
  var raised=maxf(0.,cos(phase)*sign_side)*pace
  var hip=legs[i]
  if not hind.is_empty():
   # Diagonal pairs contact together in a two-beat trot.
   hip.rotation.x=-forward*.49*pace
   hind[i].rotation.x=-hip.rotation.x
   var contact=1.06-.12*forward*forward*pace
   hip.position.y=contact+.122*raised
   hind[i].position.y=contact+.122*maxf(0.,-cos(phase)*sign_side)*pace
   continue
  var bend=raised*.91 if not knees.is_empty() else 0.
  bend+=1.93*duck+air*.64
  hip.rotation.x=-forward*travel.z*.54-bend*.54
  hip.rotation.z=forward*travel.x*.465
  if not knees.is_empty(): knees[i].rotation.x=bend
  # Lower the pivot by the loss of vertical reach at full extension.
  var reach_y=.358*cos(hip.rotation.x)+.506*cos(hip.rotation.x+bend)
  hip.position.y=reach_y*cos(hip.rotation.z)+.135*raised+air
  if arms.is_empty(): continue
  var shoulder=arms[i]
  if unit.k=="shooter":
   # Rotate both hands about the same chest pivot to maintain the grip.
   shoulder.rotation=Vector3(.055*pace*step+.095*thrust+breath,0,0)
   continue
  var reach=.27 if unit.k=="wizard" else .56
  shoulder.rotation.x=forward*travel.z*.34+breath*1.9+thrust*(reach if i else -.39)
  shoulder.rotation.z=sign_side*(.045+pace*.07+thrust*.19)
  shoulder.rotation.y=-thrust*.31
 return last_step!=floori(phase/PI) and pace>.28
