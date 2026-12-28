extends SceneTree
const DT=1./30.
func _initialize(): run.call_deferred()
func run():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=31
 var index=0
 var full="full" in OS.get_cmdline_user_args()
 for role in ["shooter","archon","warrior","king","villager","cavalry","wizard","archer"]:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,role+"0",1)
  var martial
  if role=="warrior":
   martial=preload("res://warrior_visual.gd").new()
   martial.setup(actor)
  if role=="villager": world.mesh_node(world.kit.grain0,Vector3(0,1.18,-.36),actor).name="Grain"
  var state={k="wizard" if role=="archon" else role,wait=0.,hit=0.,duck=0.,lift=0.,weapon=0,spell={},hp=100.,captures=0,cargo=0}
  var horse=role=="cavalry"
  actor.position=Vector3(-22,0,0)
  actor.rotation.y=.58 if role!="cavalry" else 1.05
  for frame in 150:
   var t=frame*DT
   var velocity=Vector3.ZERO
   state.wait=maxf(0.,state.wait-DT)
   match role:
    "shooter":
     velocity=Vector3.RIGHT*3.2*(smoothstep(0.,.29,t)-2.*smoothstep(1.,1.58,t)+smoothstep(2.54,2.94,t))
     state.duck=smoothstep(1.19,1.55,t)-smoothstep(2.48,2.81,t)
     state.lift=.93*maxf(0.,1.-pow((t-3.53)/.37,2))
    "archon":
     if t>=.52 and t<3.5: state.spell={slot=2,pulses=0,duration=3.,ends=3.5}
     else: state.spell={}
    "warrior":
     state.dance_until=4.42 if t>=.42 else 0.
     if t>=4.42: actor.rotation.y=lerp_angle(actor.rotation.y,.58,.19)
    "king":
     state.captures=int(t>1.)+int(t>3.)
    "villager":
     if t<2.5: state.directive={verb=preload("res://rts.gd").BUILD}
     else: state.erase("directive")
     state.wait=2. if t<2.5 else 0.
     state.cargo=5 if t>2.5 else 0
     velocity=Vector3.BACK*2.7*smoothstep(2.68,3.,t)
    "cavalry":
     velocity=Vector3.BACK*4.4*(smoothstep(.25,.91,t)-smoothstep(3.85,4.72,t))
    "wizard":
     if t>=.27 and t<1.6: state.spell={slot=1,duration=1.33,ends=1.6}
     elif t>=2.46 and t<4.: state.spell={slot=3,duration=1.54,ends=4.}
     else: state.spell={}
    "archer":
     if frame in [15,62,108]: state.wait=1.
   var delta=velocity.rotated(Vector3.UP,actor.rotation.y)*DT
   actor.position+=delta
   actor.pose(state,delta,DT,null,t)
   if role=="warrior": martial.update(actor,state,t)
   if role=="villager":
    var grain=actor.get_node("Grain")
    grain.visible=state.cargo>0
    grain.position=Vector3(.046*sin(actor.phase)*actor.pace,1.18+.034*cos(2.*actor.phase)*actor.pace,-.36)
    grain.rotation=Vector3(.22*actor.burden,.08*sin(actor.phase)*actor.pace,-.065*actor.turn)
   if not full and frame not in [0,25,45,70,91,108,126,149]: continue
   var center=actor.position+Vector3.UP*(1.4 if horse else 1.07+.77*state.lift-.27*actor.meditation-.18*state.duck)
   var angle=lerpf(-.64,.19,smoothstep(.12,4.85,t))
   cam.position=center+Vector3(sin(angle),.095,cos(angle))*(9.55 if role=="warrior" else 6.5 if horse else 5.54 if role in ["archon","wizard"] else 4.88+.71*state.lift)
   cam.look_at(center)
   await process_frame
   await RenderingServer.frame_post_draw
   var img=root.get_texture().get_image()
   img.save_jpg("res://.tmp/movement/frames/%04d.jpg"%index,.96)
   index+=1
  print(role," ",index)
  actor.queue_free()
 var m=preload("res://match.gd").new()
 var flyer=world.Veyra.new()
 world.add_child(flyer)
 flyer.assemble(world,true)
 var young={id=256,phase=1.2,wait=1.,hit=0.,face=1.}
 for frame in 150:
  var t=frame*DT
  m.clock=t
  young.wait=1.6-fmod(t+.2,1.6)
  young.face=1.26*sin(t*1.23)
  flyer.rotation.y=lerp_angle(flyer.rotation.y,young.face,.12)
  flyer.position=Vector3(-22.+1.15*sin(t*1.14),0.,t)
  flyer.pose(m,young,DT)
  var center=flyer.position+Vector3.UP*m.Dragon.height(young,t)
  cam.position=center+Vector3(-2.,.29,5.96)
  cam.look_at(center)
  await process_frame
  await RenderingServer.frame_post_draw
  var img=root.get_texture().get_image()
  img.save_jpg("res://.tmp/movement/frames/%04d.jpg"%index,.96)
  index+=1
 print("Flight ",index)
 world.queue_free()
 await process_frame
 quit()
