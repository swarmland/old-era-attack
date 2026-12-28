extends SceneTree
# Deterministic pose reel at 30 fps, saved in .tmp/motion-reel. Drive the same
# state edges as a snapshot so a take can be repeated across renderer changes.
const CAST=["warrior","wizard","shooter","king","cavalry"]
const DT=1./30.
func _initialize(): run.call_deferred()

func run():
 var path="res://.tmp/move/before/"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 var index=0
 var world=preload("res://.tmp/move/world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=31
 for role in CAST:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,role+"0",0)
  var state={k=role,wait=0.,hit=0.,cd=[0.,0.,0.,0.],lift=0.,duck=0.}
  var horse=role=="cavalry"
  actor.position=Vector3(-22,0,0)
  actor.rotation.y=PI*.5
  for frame in 90:
   var t=frame*DT
   var speed=(4.8 if horse else 2.75)*smoothstep(0.,.23,t)*(1.-smoothstep(1.,1.43,t))
   var delta=Vector3.RIGHT*speed*DT
   actor.position+=delta
   state.wait=maxf(0.,state.wait-DT)
   state.hit=maxf(0.,state.hit-DT)
   if frame==47:
    if role=="wizard": state.cd[0]=5.
    elif role=="king": state.cd[3]=12.
    else: state.wait=.8
   if frame==71 and role=="warrior": state.wait=.8
   if role=="shooter":
    state.duck=smoothstep(1.15,1.46,t)-smoothstep(1.83,2.06,t)
    state.lift=1.04*maxf(0.,1.-pow((t-2.34)/.325,2))
   if frame==73 and role=="king": state.hit=.13
   actor.pose(state,delta,DT,null)
   var center=actor.position+Vector3.UP*(1.31 if horse else 1.04+.69*state.lift)
   var angle=lerpf(.16,1.01,smoothstep(.12,2.83,t))
   if role in ["warrior","king","wizard"]: angle=PI-angle
   cam.position=center+Vector3(sin(angle),.083,cos(angle))*(5.98 if horse else 4.62+.74*state.lift)
   cam.look_at(center)
   await process_frame
   RenderingServer.force_draw(false)
   if root.get_texture().get_image().save_jpg(path+"%04d.jpg"%index,.96)!=OK:
    quit(1)
    return
   index+=1
  actor.queue_free()
 quit()
