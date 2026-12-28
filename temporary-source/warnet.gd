extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 var slot=int(OS.get_cmdline_user_args()[1])
 g.race=1 if slot==3 else 2
 g.shooter_race=2 if slot==1 else 0
 g.warrior_race=3 if slot==0 else 2
 root.add_child(g)
 var started=Time.get_ticks_msec()
 var sent=false
 while Time.get_ticks_msec()-started<30000:
  await process_frame
  var m=g.sim
  if g.me<0 or m.humans.size()!=8: continue
  if not sent and slot in [0,4]:
   g.issue(2,m.u[slot].p)
   sent=true
  if m.crowns[0].race==1 and m.crowns[1].race==2 and m.u[1].lineage==2 and m.u[5].lineage==0 and m.u[1].claimed and m.u[5].claimed and m.u[0].lineage==3 and m.u[4].lineage==2 and m.u[0].frenzy>m.clock and m.u[4].shield>0 and m.u[4].cd[2]>0:
   print("PASS races, orders, powers slot ",slot)
   await create_timer(2. if slot==1 else 1.).timeout
   quit()
   return
 push_error("Timeout")
 quit(1)
