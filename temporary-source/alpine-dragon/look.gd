extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.start("solo",false)
 g.hud.visible=false
 var m=g.sim
 var d=m.Dragon.DEN
 m.u[1].p=d+Vector2.DOWN*10.
 m.clock=m.Dragon.WAKE
 m.Dragon.update(m)
 var boss=m.u[m.raid.id]
 var w=g.world
 w.showcase(-1,0,0.,1)
 var key=OS.get_cmdline_user_args()[0]
 var out="res://.tmp/alpine-dragon/"+key+"/"
 DirAccess.make_dir_recursive_absolute(out)
 # Each still uses a fixed clock. Capture resting views before combat.
 var views={
  "alpine":[33,Vector3(10,2.65,9),Vector3(0,2.65,.4)],
  "full":[48,Vector3(3,1.8,13),Vector3(0,3.,0)],
  "portrait":[43,Vector3(4,4.8,7.6),Vector3(0,3.58,2.98)],
  "side":[40,Vector3(12,3,8),Vector3(0,3.,0)],
  "potato":[48,Vector3(3,1.8,13),Vector3(0,3.,0)],
  "front":[52,Vector3(-2.,2.4,9.),Vector3(0,3.4,1.)],
  "raid":[]
 }
 var at=w.pos(d)
 for key_view in views:
  var raid=key_view=="raid"
  g.set_graphics(0 if key_view=="potato" else 3)
  m.raid.fight=key_view=="front" or raid
  m.raid.angry=key_view=="front"
  boss.wait=.62 if key_view=="front" else 0.
  if raid:
   m.u[1].p=Vector2(0,-33)
   g.pitch=.14
   g.yaw=0.
  else:
   var view=views[key_view]
   w.cam.projection=Camera3D.PROJECTION_PERSPECTIVE
   w.cam.fov=view[0]
   w.cam.position=at+view[1]
   w.cam.look_at(at+view[2])
  for j in (22 if m.raid.fight else 6):
   m.effects.clear()
   if raid: g.camera(.033)
   w.render(m,1,.033)
   if not raid: w.view_model.visible=false
   await process_frame
   RenderingServer.force_draw(false)
  if root.get_texture().get_image().save_png(out+key_view+".png")!=OK:
   quit(1)
   return
 if "motion" in OS.get_cmdline_user_args():
  m.u[1].p=d+Vector2.DOWN*10.
  g.set_graphics(3)
  var origin=w.pos(d)
  m.raid.fight=true
  for j in 150:
   var t=j/30.
   m.clock=m.Dragon.WAKE+t
   boss.wait=maxf(0.,3.7-t)
   var close=j<90
   w.cam.fov=43 if close else 49
   w.cam.position=origin+(Vector3(4,4.8,7.6) if close else Vector3(7,2.5,13))
   w.cam.look_at(origin+(Vector3(0,4.3,2.3) if close else Vector3(0,3.,0)))
   w.render(m,1,1./30.)
   w.view_model.visible=false
   await process_frame
   RenderingServer.force_draw(false)
   if root.get_texture().get_image().save_jpg(out+"pose%03d.jpg"%j,.98)!=OK:
    quit(1)
    return
 g.queue_free()
 await process_frame
 quit()
