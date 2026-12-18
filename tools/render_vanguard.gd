extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var world=preload("res://render/world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=30
 var path="res://.tmp/vanguard/"
 DirAccess.make_dir_recursive_absolute(path)
 var reel="reel" in OS.get_cmdline_user_args()
 for team in 2:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,"warrior"+str(team),0)
  actor.position=Vector3(-9,0,0)
  var state={k="warrior",wait=0.,hit=0.,cd=[0.,0.,0.,0.]}
  for frame in 150:
   var dt=1./30.
   var speed=3.65*smoothstep(27.,42.,frame)*(1.-smoothstep(81.,92.,frame))
   var delta=Vector3.BACK*speed*dt
   actor.position+=delta
   if frame==97 or frame==122: state.wait=.64
   else: state.wait=maxf(0.,state.wait-dt)
   actor.pose(state,delta,dt,null)
   if not reel and frame not in [0,32,56,73,101,105,126,149]: continue
   var focus=actor.position+Vector3.UP*(1.05+.42*smoothstep(126.,149.,frame))
   var angle=.42+3.8*smoothstep(0.,76.,frame)+2.51*smoothstep(76.,142.,frame)
   cam.position=focus+Vector3(sin(angle),.064,cos(angle))*(4.69-2.18*smoothstep(126.,149.,frame))
   cam.look_at(focus)
   await process_frame
   RenderingServer.force_draw(false)
   if root.get_texture().get_image().save_jpg(path+"%04d.jpg"%(frame+150*team),.97)!=OK:
    quit(1)
    return
  actor.queue_free()
 world.queue_free()
 await process_frame
 quit()
