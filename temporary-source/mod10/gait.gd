extends Node3D

# All motion is local to the renderer. Keep the root at ground level for
# selection, shadows and the guardian's orbit.
var torso=Node3D.new()
var legs=[]
var arms=[]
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
 torso.position.y=.59
 body=world.mesh_node(world.kit[key],Vector3.DOWN*.59,torso)
 for side in [-1,1]:
  var hip=Node3D.new()
  add_child(hip)
  hip.position.y=.58
  world.mesh_node(world.kit[key+str(side)],Vector3.DOWN*.58,hip)
  legs.append(hip)
  if not world.kit.has(key+str(side*2)): continue
  var shoulder=Node3D.new()
  torso.add_child(shoulder)
  var pivot=Vector3(.395*side,1.11,0)
  shoulder.position=pivot-Vector3.UP*.59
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
 var lift=.055*step*step*pace
 var breath=sin(breath_time)*.013*(1.-pace)
 torso.position=Vector3(.034*step*pace,.59+lift+breath,thrust*.072)
 torso.rotation=Vector3(.105*travel.z+.17*thrust-.12*unit.hit/.13,
  -.13*step*travel.z+.32*thrust,-.047*step*pace-.08*travel.x)
 body.material_overlay=overlay
 for i in 2:
  var sign_side=2*i-1
  var forward=step*sign_side
  var raised=maxf(0.,cos(phase)*sign_side)*pace
  var hip=legs[i]
  hip.rotation.x=-forward*travel.z*.68
  hip.rotation.z=forward*travel.x*.49
  # Lift the recovering foot and allow the planted leg to reach the ground.
  hip.position.y=.58-.095*forward*forward*pace+.115*raised
  if arms.is_empty(): continue
  var shoulder=arms[i]
  var reach=.27 if unit.k=="wizard" else .56
  shoulder.rotation.x=forward*travel.z*.34+breath*1.9+thrust*(reach if i else -.39)
  shoulder.rotation.z=sign_side*(.045+pace*.07+thrust*.19)
  shoulder.rotation.y=-thrust*.31
 return last_step!=floori(phase/PI) and pace>.28
