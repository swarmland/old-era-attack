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
 var d=m.Dragon.DEN
 m.clock=m.Dragon.WAKE
 m.Dragon.update(m)
 for b in m.u.values():
  if b.k in ["palace","farm"]:
   print(b.k,b.p,b.face)
   b.crop=3
 for j in 3: m.spawn("wall",0,Vector2(-27+j*2.35,-1))
 var saved={}
 for id in [0,2,3]:
  var b=m.u[id]
  saved[id]=[b.p,b.face]
  b.p=Vector2(-42.+id*4.,-1.)
  b.face=.0
 var shots=[
 ["king",Vector3(-29.45,2.38,.46),Vector3(-30,2.18,-1.)],
 ["mage",Vector3(-33.45,2.38,.46),Vector3(-34,2.18,-1.)],
 ["knight",Vector3(-41.45,2.38,.46),Vector3(-42,2.18,-1.)],
 ["ford",Vector3(-4,1.7,18),Vector3(0,.02,15)],
 ["farm",Vector3(-62,2.25,23),Vector3(-67,1.05,17)],
 ["gate",Vector3(-61,2.1,5),Vector3(-74,2.45,0)],
 ["city",Vector3(-80,2,3),Vector3(-88,4.3,0)],
 ["wall",Vector3(-22,2,5),Vector3(-25,1.4,-1)],
 ["raid",Vector3(7.6,1.1,-40),Vector3(4.4,.71,-47)],
 ["keep",Vector3(-83,29,14),Vector3(-83,0,0)],
 ["crops",Vector3(-67,8,21),Vector3(-67,0,17)]]
 for shot in shots:
  if key=="before" and shot[0] not in ["king","mage","knight"]: continue
  if shot[0]=="ford":
   for id in saved:
    m.u[id].p=saved[id][0]
    m.u[id].face=saved[id][1]
  var cam=w.cam
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL if shot[0] in ["keep","crops"] else Camera3D.PROJECTION_PERSPECTIVE
  cam.size=25 if shot[0]=="keep" else 8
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
  root.get_texture().get_image().save_png("res://.tmp/craft/"+key+"-"+shot[0]+".png")
 g.queue_free()
 await process_frame
 quit()
