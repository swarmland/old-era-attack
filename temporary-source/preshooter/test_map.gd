extends SceneTree
var g
var errors=0

func check(ok,description):
 if ok: print("PASS ",description)
 else:
  errors+=1
  push_error(description)

func key(k):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 g._unhandled_input(e)

func mouse(p,button,pressed=true):
 var e=InputEventMouseButton.new()
 e.button_index=button
 e.pressed=pressed
 e.position=p
 g._unhandled_input(e)

func _initialize():
 run.call_deferred()

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=3
 g.start("solo")
 await process_frame
 await process_frame
 var atlas=g.hud.atlas
 var target=Vector2(-15,11)
 var king=g.sim.u[3]
 var old=king.goal
 check(atlas.unproject(atlas.project(target)).is_equal_approx(target),"Compact coordinates")
 mouse(atlas.project(target),1)
 check(g.focus.is_equal_approx(target) and king.goal==old,"King pan without movement")
 var e=InputEventMouseMotion.new()
 e.position=atlas.project(Vector2(21,-7))
 g._unhandled_input(e)
 check(g.focus.is_equal_approx(Vector2(21,-7)),"Drag camera")
 mouse(e.position,1,false)
 key(KEY_M)
 check(atlas.expanded and atlas.unproject(atlas.project(target)).is_equal_approx(target),"Expanded coordinates")
 mouse(atlas.project(target),2)
 check(king.goal.is_equal_approx(target),"King move")
 key(KEY_ESCAPE)
 check(not atlas.expanded and g.me==3,"Escape closes only the map")
 check(not atlas.revealed(g.sim.u[7],0),"Enemy concealed")
 check(atlas.revealed(g.sim.u[7],1),"Teammate visible")
 mouse(Vector2(90,435),1)
 check(g.placement==26,"Select armory")
 key(KEY_ESCAPE)
 check(g.placement==-1 and g.me==3,"Cancel placement")
 g.reset()
 g.pick=0
 g.start("solo")
 mouse(atlas.project(target),1)
 check(g.sim.u[0].goal.is_equal_approx(target),"Warrior movement")
 mouse(Vector2(60,131),1)
 check(g.sim.u[0].items.size()==1,"Shop purchase")
 for role in [1,2]:
  g.reset()
  g.pick=role
  g.start("solo")
  key(KEY_M)
  var press=InputEventMouseButton.new()
  press.button_index=1
  press.pressed=true
  press.position=root.get_final_transform()*atlas.bounds.get_center()
  press.global_position=press.position
  Input.parse_input_event(press)
  Input.flush_buffered_events()
  check(not g.wants_fire(),"Fire disabled on expanded map")
  press=press.duplicate()
  press.pressed=false
  Input.parse_input_event(press)
  Input.flush_buffered_events()
  var yaw=g.yaw
  e.relative=Vector2(25,25)
  g._unhandled_input(e)
  key(KEY_Q)
  check(atlas.expanded and g.yaw==yaw and g.sim.u[role].cd[0]==0,"Map suppresses aiming and abilities")
  key(KEY_M)
  check(not atlas.expanded,"Return to combat")
 quit(errors)
