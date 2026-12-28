extends SceneTree
func _initialize(): run.call_deferred()
func run():
 seed(708)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.start("solo",false)
 g.hud.visible=false
 var m=g.sim
 var w=g.world
 w.showcase(-1,0,0.,1)
 var key=OS.get_cmdline_user_args()[0]
 g.set_graphics(0 if key=="low" else 3)
 var guardian=m.spawn("treant",0,Vector2(-25,1))
 guardian.face=.32
 var shots=[
 ["elder",Vector3(-23.3,1.52,6.32),Vector3(-25,2.37,1)],
 ["light",Vector3(-36,1.4,13.4),Vector3(-41,3.92,17.)],
 ["trail",Vector3(-43,1.15,10),Vector3(-38,1.38,18)],
 ["leaves",Vector3(-44,2.6,17),Vector3(-41,3.04,18)],
 ["oak",Vector3(-11,1.3,11),Vector3(-14,2.45,9)],
 ["grove",Vector3(-7,1.8,11),Vector3(-15,2.,9)],
 ["path",Vector3(-18,.87,14),Vector3(-9,1.6,6)],
 ["meadow",Vector3(-33,1.33,12),Vector3(-42,1.,20)],
 ["bank",Vector3(-3.6,1.24,4.9),Vector3(0,.4,4)],
 ["road",Vector3(-52,2,0),Vector3(-66,3,0)],
 ["hill",Vector3(-16,26,24),Vector3(-16,0,10)]]
 for shot in shots:
  if key=="before" and shot[0]!="elder": continue
  var cam=w.cam
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL if shot[0] in ["hill"] else Camera3D.PROJECTION_PERSPECTIVE
  cam.size=19
  cam.fov=55
  cam.position=shot[1]
  cam.look_at(shot[2])
  m.u[1].p=Vector2(shot[2].x,shot[2].z)+Vector2.DOWN*3.
  for j in 5:
   m.effects.clear()
   w.render(m,1,.033)
   w.view_model.visible=false
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/wild/"+key+"-"+shot[0]+".png")
 g.queue_free()
 await process_frame
 quit()
