extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 var slot=int(OS.get_cmdline_user_args()[1])
 g.race=1 if slot==3 else 2
 g.shooter_race=2 if slot==1 else 0
 g.warrior_race=3 if slot==0 else 2
 g.wizard_race=3 if slot==2 else 2
 root.add_child(g)
 var started=Time.get_ticks_msec()
 var sent=false
 while Time.get_ticks_msec()-started<30000:
  await process_frame
  var m=g.sim
  if g.me<0 or m.humans.size()!=8: continue
  if not sent and slot in [2,6]:
   g.issue(0,m.u[slot].p)
   g.issue(3,m.u[slot].p+Vector2(10 if slot==2 else -10,0))
   sent=true
  if m.crowns[0].race==1 and m.crowns[1].race==2 and m.u[1].lineage==2 and m.u[5].lineage==0 and m.u[1].claimed and m.u[5].claimed and m.u[0].lineage==3 and m.u[4].lineage==2 and m.u[2].lineage==3 and m.u[6].lineage==2 and m.u[2].boost>0 and m.u[6].shield>0 and m.has(0,"wall") and m.has(1,"wall") and m.u[6].mana<70 and m.u[2].mana<70:
   print("PASS races, orders, powers slot ",slot)
   await create_timer(2. if slot==1 else 1.).timeout
   quit()
   return
 push_error("Timeout")
 quit(1)
