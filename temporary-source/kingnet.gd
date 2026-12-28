extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 var slot=int(OS.get_cmdline_user_args()[1])
 g.race=2 if slot==3 else 0
 root.add_child(g)
 var started=Time.get_ticks_msec()
 var sent=false
 while Time.get_ticks_msec()-started<30000:
  await process_frame
  var m=g.sim
  if g.me<0 or m.humans.size()!=8: continue
  if not sent and slot in [3,7]:
   g.issue(36,Vector2(0,12))
   g.issue(3,m.u[slot].home)
   sent=true
  if m.crowns[0].race==2 and m.crowns[1].race==0 and m.crowns[0].guard[2] and m.crowns[1].guard[2] and m.u[3].cd[3]>0 and m.u[7].cd[3]>0:
   print("PASS races, orders, powers slot ",slot)
   await create_timer(2. if slot==0 else 1.).timeout
   quit()
   return
 push_error("Timeout")
 quit(1)
