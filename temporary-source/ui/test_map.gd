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
 var msaa=root.msaa_3d
 key(KEY_F8)
 check(g.fast and not g.world.sun.shadow_enabled and not g.world.leaves.visible and not g.world.daylight.visible and not g.world.grasses.visible and root.msaa_3d==Viewport.MSAA_DISABLED,"Performance mode reduces render load")
 key(KEY_F8)
 check(not g.fast and g.world.sun.shadow_enabled and g.world.leaves.visible and g.world.daylight.visible and g.world.grasses.visible and root.msaa_3d==msaa,"Quality restores original settings")
 var parity=true
 for unit in g.sim.u.values():
  if g.world.in_sight(unit.p)!=g.sim.seen(unit.p,0): parity=false
 check(parity,"Rendered sight matches simulation for every unit and deposit")
 key(KEY_T)
 check(g.roster and g.sim.humans.size()==1,"T shows the live roster with seven AI")
 key(KEY_V)
 check(g.sim.u[3].call_ready>g.sim.clock,"King can request backup from the roster")
 key(KEY_ESCAPE)
 check(not g.roster and g.me==3,"Esc closes roster without leaving")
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
 mouse(atlas.project(target),MOUSE_BUTTON_MIDDLE)
 check(g.sim.rallies[0].is_empty(),"Backup cooldown blocks rally")
 king.call_ready=0.
 mouse(atlas.project(target),MOUSE_BUTTON_MIDDLE)
 check(g.sim.rallies[0][3].p.is_equal_approx(target) and king.goal==old,"Middle click rallies without moving the King")
 await process_frame
 mouse(atlas.project(target),2)
 check(g.sim.Fort.inside(0,king.goal),"King movement stays in courtyard")
 var mine=g.sim.Vale.closest(g.sim,Vector2(-35,-15))
 var hover=InputEventMouseMotion.new()
 hover.position=root.get_final_transform()*atlas.project(mine.p)
 hover.global_position=hover.position
 Input.parse_input_event(hover)
 Input.flush_buffered_events()
 var one=InputEventKey.new()
 one.keycode=KEY_Q
 one.shift_pressed=true
 one.pressed=true
 g._unhandled_input(one)
 check(g.sim.u[10].job==mine.id and g.sim.u[13].job!=mine.id,"Shift Q on expanded map assigns one worker")
 king.cd[0]=0.
 key(KEY_Q)
 check(g.sim.u[13].job==mine.id and atlas.expanded,"Q sends all workers without closing map")
 king.cd[0]=0.
 key(KEY_G)
 check(not g.sim.u[10].manual and not g.sim.u[13].manual,"G restores auto gather on expanded map")
 key(KEY_ESCAPE)
 check(not atlas.expanded and g.me==3,"Escape closes only the map")
 check(not atlas.revealed(g.sim.u[7],0),"Enemy concealed")
 check(atlas.revealed(g.sim.u[7],1),"Teammate visible")
 mouse(Vector2(90,435),1)
 check(g.placement==26,"Select armory")
 key(KEY_ESCAPE)
 check(g.placement==-1 and g.me==3,"Cancel placement")
 key(KEY_Y)
 check(g.placement==20+g.sim.Pop.FIELD,"King can preview a farm from the keyboard")
 key(KEY_ESCAPE)
 mouse(Vector2(g.hud.size.x-227,431),1)
 check(g.placement==20+g.sim.Pop.FIELD,"King can preview a farm from the population panel")
 key(KEY_ESCAPE)
 key(KEY_U)
 check(g.sim.Fort.guards(g.sim,0)==4,"King reserve hotkey adds two courtyard defenders")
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
  var pointer=InputEventMouseMotion.new()
  pointer.position=root.get_final_transform()*atlas.project(target)
  pointer.global_position=pointer.position
  Input.parse_input_event(pointer)
  Input.flush_buffered_events()
  key(KEY_V)
  check(g.sim.rallies[0].has(role) and g.sim.rallies[0][role].p.distance_to(target)<.1,"V rallies at cursor for role %d"%role)
  var yaw=g.yaw
  e.relative=Vector2(25,25)
  g._unhandled_input(e)
  key(KEY_Q)
  check(atlas.expanded and g.yaw==yaw and g.sim.u[role].cd[0]==0,"Map suppresses aiming and abilities")
  key(KEY_M)
  check(not atlas.expanded,"Return to combat")
 var mage=g.sim.u[2]
 mage.hp=80
 var heal=InputEventKey.new()
 heal.keycode=KEY_Q
 heal.shift_pressed=true
 heal.pressed=true
 g._unhandled_input(heal)
 check(mage.hp==165 and mage.mana==80,"Shift Q heals the Wizard while aiming away")
 var preview=InputEventMouseButton.new()
 preview.button_index=MOUSE_BUTTON_RIGHT
 preview.pressed=true
 Input.parse_input_event(preview)
 Input.flush_buffered_events()
 await process_frame
 await process_frame
 check(g.world.spell_preview.walls.size()==3 and g.world.wall_ghosts[0].visible,"Right button previews wall sections")
 key(KEY_M)
 await process_frame
 await process_frame
 check(g.world.spell_preview.is_empty() and not g.world.wall_ghosts[0].visible,"Expanded map hides wall preview")
 preview.pressed=false
 Input.parse_input_event(preview)
 Input.flush_buffered_events()
 key(KEY_M)
 g.reset()
 g.pick=2
 g.side=1
 g.wizard_race=2
 g.start("solo")
 g.issue(3,Vector2(24,0))
 await process_frame
 await process_frame
 var wall=g.sim.u[g.sim.serial-1]
 check(wall.k=="wall" and g.world.models.has(wall.id) and g.world.models[wall.id].mesh!=null,"Ember Wizard walls have a mesh")
 quit(errors)
