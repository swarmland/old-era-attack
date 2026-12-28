extends SceneTree
var g
var actions=0
func key(k):
 var e=InputEventKey.new()
 e.keycode=k
 e.shift_pressed=randf()<.21
 for pressed in [true,false]:
  e.pressed=pressed
  g._unhandled_input(e)
func mouse():
 var e=InputEventMouseButton.new()
 e.button_index=[1,1,1,2,2,3,4,5].pick_random()
 e.position=Vector2(randf(),randf())*g.hud.size
 e.shift_pressed=randf()<.3
 e.pressed=true
 g._unhandled_input(e)
 var motion=InputEventMouseMotion.new()
 motion.position=e.position+Vector2.from_angle(randf()*TAU)*145.
 motion.relative=motion.position-e.position
 g._unhandled_input(motion)
 e.position=motion.position
 e.pressed=false
 g._unhandled_input(e)
func _initialize(): run.call_deferred()
func run():
 seed(573853)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 for slot in [3,1,2,0,7,5,6,4]:
  g.pick=slot%4
  g.side=slot/4
  g.start("solo",false)
  if g.me!=slot:
   print("WRONG ",slot," ",g.me)
   quit(1)
   return
  g.camera(.016)
  await process_frame
  for i in 6400:
   if g.me!=slot:
    print("LOST ",slot," ",i)
    quit(1)
    return
   if g.options or g.comms.busy(): key(KEY_ESCAPE)
   elif randf()<.38: mouse()
   else: key([KEY_TAB,KEY_ESCAPE,KEY_ESCAPE,KEY_ESCAPE,KEY_M,KEY_L,KEY_K,KEY_F,KEY_F2,KEY_Q,KEY_E,KEY_T,KEY_R,KEY_Z,KEY_V,KEY_N,KEY_1,KEY_4,KEY_6,KEY_8,KEY_H,KEY_Y,KEY_M,KEY_F7,KEY_B,KEY_SPACE,KEY_F1,KEY_M,KEY_TAB,KEY_F,KEY_C,KEY_ENTER].pick_random())
   if i%23==0:
    g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
    if g.panning or g.tap_fire or g.squad_ui.drag or g.dragging_map or not g.stroke.is_empty():
     print("STUCK INPUT ",slot," ",i)
     quit(1)
     return
    g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
   actions+=1
   g._process(.05)
   if i%6==0: await process_frame
   if int(g.options)+int(g.roster)+int(g.build_open)+int(g.hud.atlas.expanded)>1 or not g.focus.is_finite():
    print("OVERLAP ",slot," ",i," ",g.options," ",g.roster," ",g.build_open," ",g.hud.atlas.expanded)
    quit(1)
    return
  print("UI ",slot," ",actions," events, game time ",g.sim.clock)
  g.reset()
  if g.marker>0. or g.tap_fire or g.roster or g.build_open or g.dragging_map or g.hud.atlas.expanded:
   print("STALE ",slot)
   quit(1)
   return
  await process_frame
 g.queue_free()
 await process_frame
 print("FINAL ",actions)
 quit()
