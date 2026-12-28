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
  if not sent and slot==1:
   var a=m.u[1]
   var b=m.u[6]
   b.streak=3
   m.reward(m.u[0],0,100)
   m.hurt(a,b,500)
   sent=true
  if not sent and slot==0 and m.u[0].points==1:
   g.issue(8,m.u[0].p)
   g.issue(5,m.u[0].p)
   sent=true
  if m.u[1].gold==140 and m.u[1].streak==1 and m.u[6].streak==0 and m.u[0].level==2 and m.u[0].points==0 and m.u[0].gold==20 and is_equal_approx(m.u[0].power,1.34):
   print("PASS shutdown, gear, talent slot ",slot)
   await create_timer(2. if slot==1 else 1.).timeout
   quit()
   return
 push_error("Timeout")
 quit(1)
