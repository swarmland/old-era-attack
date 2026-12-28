extends SceneTree
var g
var errors=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  errors+=1
  push_error(label)

func key(k):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 g._unhandled_input(e)

func click(id):
 for button in g.hud.buttons:
  if button[1]!=id: continue
  var e=InputEventMouseButton.new()
  e.button_index=1
  e.pressed=true
  e.position=button[0].get_center()
  g._unhandled_input(e)
  return
 check(false,"Missing menu button %d"%id)

func refresh():
 await process_frame
 await process_frame

func _initialize(): run.call_deferred()
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await refresh()
 check(not g.address.visible and g.hud.lobby_mode==0,"Solo hides connection settings")
 click(22)
 await refresh()
 check(g.address.visible,"Join reveals the host address")
 g.address.text=""
 click(6)
 check(g.mode=="menu" and g.status!="","Empty address keeps the lobby open")
 click(21)
 await refresh()
 check(not g.address.visible and g.hud.lobby_mode==1,"Host hides the address")
 click(20)
 click(5)
 key(KEY_UP)
 check(g.pick==3 and g.side==1,"Arrow keys wrap role selection")
 # Seven model pieces and three stacked pedestal discs per preview.
 for r in 4:
  click(r)
  await refresh()
  for lineage in (4 if r%2==0 else 3):
   click(11+lineage)
   await refresh()
   check(g.selection()==lineage and g.world.champion.visible and g.world.champion.get_child_count()==10,"Preview role %d lineage %d"%[r,lineage])
  key(KEY_RIGHT)
  check(g.selection()==0,"Lineage navigation wraps")
 click(2)
 await refresh()
 key(KEY_ENTER)
 await refresh()
 check(g.mode=="solo" and g.me==6,"Enter starts chosen role and banner")
 key(KEY_T)
 await refresh()
 check(g.roster and not g.wants_fire() and g.input_dir()==Vector2.ZERO,"Roster blocks movement and attacks")
 click(35)
 check(not g.roster and not g.options,"Roster close button resumes control")
 key(KEY_M)
 key(KEY_T)
 check(g.roster and not g.hud.atlas.expanded,"Roster replaces tactical map")
 key(KEY_ESCAPE)
 check(not g.roster and not g.options,"Escape dismisses roster before match menu")
 key(KEY_ESCAPE)
 var time=g.sim.clock
 await refresh()
 g._process(.1)
 check(g.options and g.sim.clock==time,"Esc freezes solo simulation")
 var index=g.sim.u[6].cd[0]
 key(KEY_Q)
 check(g.sim.u[6].cd[0]==index,"Menu blocks combat abilities")
 click(24)
 click(9)
 check(g.sound.muted and g.fast,"Audio and graphics controls")
 click(31)
 await refresh()
 check(g.confirm_leave and g.options,"Leaving requires confirmation")
 click(32)
 await refresh()
 check(not g.confirm_leave and g.options,"Stay returns to match menu")
 click(6)
 await refresh()
 g._process(.1)
 check(not g.options and g.sim.clock>time,"Resume restores live play")
 g.mode="host"
 key(KEY_ESCAPE)
 time=g.sim.clock
 g._process(.1)
 check(g.options and g.sim.clock>time,"Online menu leaves simulation running")
 g.mode="solo"
 key(KEY_ESCAPE)
 var prior=g.sim
 g.sim.u[6].kills=3
 g.sim.winner=1
 await refresh()
 click(6)
 await refresh()
 check(g.mode=="solo" and g.sim!=prior and g.sim.winner==-1 and g.me==6 and g.sim.u[6].kills==0,"Play again creates a fresh match")
 key(KEY_ESCAPE)
 await refresh()
 click(31)
 await refresh()
 click(33)
 await refresh()
 check(g.mode=="menu" and g.me==-1 and not g.options,"Leave returns to the hall")
 g.mode="connecting"
 g.retry.ticket="temporary"
 g.retry.schedule(g.elapsed)
 key(KEY_ESCAPE)
 check(g.mode=="menu" and g.retry.ticket.is_empty() and g.retry.until==0.,"Escape cancels reconnect and clears ticket")
 g.mode="connecting"
 g.retry.schedule(g.elapsed)
 g.elapsed=g.retry.until+1.
 g.check_connections()
 check(g.mode=="menu" and g.status.contains("Reconnect timed out"),"Reconnect deadline returns to menu")
 g.queue_free()
 await refresh()
 quit(errors)
