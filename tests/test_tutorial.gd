extends "res://tests/test_menu.gd"

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await refresh()
 for role in 4:
  for lineage in g.Loadouts.count(role):
   await practice(role,lineage)
 g.start_tutorial()
 key(KEY_M)
 key(KEY_N)
 check(not g.hud.atlas.expanded and g.tutorial.step==g.Tutorial.INSPECT,"Skip map lesson closes overlay")
 key(KEY_N)
 check(g.tutorial.step==g.Tutorial.MOVE and not g.tutorial_paused(),"Keyboard alternative resumes play")
 g.reset()
 g.start_tutorial()
 key(KEY_M)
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

func practice(role,lineage):
 g.pick=role
 g.side=(role+lineage)%2
 g.choose_lineage(lineage)
 await refresh()
 click(36)
 await refresh()
 g._process(.1)
 key(KEY_V)
 var a=g.sim.u[g.me]
 check(g.Loadouts.lineage(g.sim,a)==lineage,"Selected lineage %d for role %d"%[lineage,role])
 check(g.mode=="solo" and a.role==role and g.sim.clock==0 and a.call_ready==0,"Paused opening for role %d"%role)
 key(KEY_M)
 await refresh()
 check(g.hud.atlas.expanded and g.sim.clock==0,"Map study")
 key(KEY_M)
 check(g.tutorial.step==g.Tutorial.MAP and g.sim.clock==0,"Closing early keeps map lesson available")
 key(KEY_M)
 key(KEY_L)
 await refresh()
 check(g.hud.atlas.water_view and g.tutorial.water_seen and g.sim.clock==0,"Water study stays paused")
 key(KEY_M)
 key(KEY_F1)
 key(KEY_F1,false)
 check(g.tutorial.step==g.Tutorial.INSPECT,"F1 without inspection does not count")
 key(KEY_F1)
 var hover=InputEventMouseMotion.new()
 hover.position=g.hud.inspect_box(1).get_center()
 g._unhandled_input(hover)
 check(g.tutorial.inspected and g.sim.clock==0,"Inspecting a role control registers")
 key(KEY_F1,false)
 check(g.tutorial.step==g.Tutorial.MOVE and not g.comms.busy(),"Release resumes controls")
 if g.Roster.click_hero(role): g.issue(g.Cmd.MOVE,a.p+Vector2(6 if a.t==0 else -6,0))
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
 if g.Roster.click_hero(role):
  key(KEY_E)
  check(g.stroke.is_empty() and not a.get("spell",{}) and a.cd[1]==0,"Unlearned E cannot draw or cast")
  mouse_skill(1)
 var practice_action=func():
  if role!=1:
   key([KEY_E,KEY_F,KEY_E,KEY_G][role])
   if role==0 or role==2: key(KEY_E,false)
  else:
   var zoom=InputEventMouseButton.new()
   zoom.button_index=MOUSE_BUTTON_RIGHT
   zoom.pressed=true
   g._unhandled_input(zoom)
 var hp=a.hp
 if role==g.Roster.KING: a.hp=0
 else: a.blind=1
 practice_action.call()
 check(g.tutorial.step==g.Tutorial.FIRST,"Blocked action ignored")
 a.hp=hp
 a.blind=0
 practice_action.call()
 if role==2:
  for j in (56 if lineage==1 else 12): g._process(.1)
 await refresh()
 check(g.tutorial.step==g.Tutorial.SECOND,"First role action")
 if g.Roster.click_hero(role): mouse_skill(0)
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
 if role==2:
  for j in (45 if lineage==1 else 12): g._process(.1)
 await refresh()
 check(g.tutorial.step==g.Tutorial.SPECIAL,"Second role action")
 match role:
  0:
   mouse_skill(2)
   key(KEY_F)
  1: key(KEY_R)
  2:
   mouse_skill(3)
   var target=a.p+Vector2(10 if a.t==0 else -10,0)
   for plant in g.sim.u.values():
    if plant.has("sapling"): target=plant.p
   g.issue(g.Cmd.ULTIMATE,target)
  3:
   var field=g.tutorial.farm(g.sim,a.t)
   check(g.focus==field.p,"Camera finds friendly farm")
   g.issue(g.Cmd.GATHER,Vector2.ZERO)
   check(g.tutorial.step==g.Tutorial.SPECIAL,"Empty ground cannot complete farming")
   for j in 12: g._process(.1)
   g.issue(g.Cmd.GATHER,field.p)
   check(g.sim.u.values().any(func(b): return b.k=="villager" and b.job==field.id),"Farm has an assigned worker")
 if role==2:
  for j in ceili(a.spell.get("duration",0.)*10.)+3: g._process(.1)
 await refresh()
 check(g.tutorial.step==g.Tutorial.BACKUP,"Special role action")
 g.issue(g.Cmd.RALLY,a.p)
 check(g.tutorial.step==g.Tutorial.BACKUP and a.call_ready>g.sim.clock,"Rally does not count as an escort")
 key(KEY_V)
 check(g.tutorial.step==g.Tutorial.BACKUP,"Backup cooldown does not count")
 a.call_ready=0.
 key(KEY_V)
 await refresh()
 check(g.tutorial.step==g.Tutorial.DONE,"Escort")
 var match_before=g.sim
 key(KEY_ENTER)
 check(g.tutorial==null and g.sim==match_before,"Continue match")
 g.reset()

func mouse_skill(i):
 g._process(.05)
 var e=InputEventMouseButton.new()
 e.pressed=true
 e.button_index=MOUSE_BUTTON_LEFT
 e.position=g.hud.skill_box(i).get_center()
 g._unhandled_input(e)
 check(g.sim.u[g.me].ranks[i]==1,"Learn practice skill "+str(i))
