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
  var west=m.Vale.closest(m,Vector2(-35,-15))
  var east=m.Vale.closest(m,Vector2(35,15))
  if not sent and slot in [3,7]:
   g.issue(0,west.p if slot==3 else east.p)
   sent=true
  if west.stock<180 and east.stock<180 and m.u[10].job==west.id and m.u[53].job==east.id and m.u[10].manual and m.u[53].manual:
   print("PASS Vale workers and mirrored mine reserves slot ",slot)
   await create_timer(2. if slot==1 else 1.).timeout
   quit()
   return
 push_error("Timeout")
 quit(1)
