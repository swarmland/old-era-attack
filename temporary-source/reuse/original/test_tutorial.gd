extends "res://.tmp/reuse/original/test_menu.gd"

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await refresh()
 for role in 4:
  g.pick=role
  g.side=role%2
  await refresh()
  click(36)
  await refresh()
  g._process(.1)
  key(KEY_V)
  var a=g.sim.u[g.me]
  check(g.mode=="solo" and a.role==role and g.sim.clock==0 and a.call_ready==0,"Paused opening for role %d"%role)
  key(KEY_M)
  await refresh()
  check(g.hud.atlas.expanded and g.sim.clock==0,"Map study")
  key(KEY_M)
  if role==0: g.issue(10,a.p+Vector2(6,0))
  var move=InputEventKey.new()
  move.keycode=KEY_W
  move.pressed=true
  Input.parse_input_event(move)
  Input.flush_buffered_events()
  for j in 8: g._process(.1)
  move=move.duplicate()
  move.pressed=false
  Input.parse_input_event(move)
  Input.flush_buffered_events()
  await refresh()
  check(g.tutorial.step==g.Tutorial.FIRST,"Movement")
  var action=[KEY_E,KEY_F,KEY_E,KEY_G][role]
  a.blind=1
  key(action)
  check(g.tutorial.step==g.Tutorial.FIRST,"Blocked action ignored")
  a.blind=0
  key(action)
  await refresh()
  check(g.tutorial.step==g.Tutorial.SECOND,"First role action")
  match role:
   0: key(KEY_Q)
   1:
    var shot=InputEventMouseButton.new()
    shot.button_index=MOUSE_BUTTON_LEFT
    shot.pressed=true
    Input.parse_input_event(shot)
    Input.flush_buffered_events()
    g._process(.1)
    shot=shot.duplicate()
    shot.pressed=false
    Input.parse_input_event(shot)
    Input.flush_buffered_events()
   2:
    var heal=InputEventKey.new()
    heal.pressed=true
    heal.keycode=KEY_Q
    heal.shift_pressed=true
    g._unhandled_input(heal)
   3: key(KEY_E)
  await refresh()
  check(g.tutorial.step==g.Tutorial.BACKUP,"Second role action")
  key(KEY_V)
  await refresh()
  check(g.tutorial.step==g.Tutorial.DONE,"Escort")
  var match_before=g.sim
  key(KEY_ENTER)
  check(g.tutorial==null and g.sim==match_before,"Continue match")
  g.reset()
 g.start_tutorial()
 key(KEY_H)
 g._process(.1)
 check(g.tutorial==null and g.sim.clock>0,"Skip resumes simulation")
 g.reset()
 g.start_tutorial()
 g.reset()
 key(KEY_ENTER)
 check(g.tutorial==null and g.mode=="solo","Normal solo stays independent")
 g.queue_free()
 await refresh()
 quit(errors)
