extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 var host=OS.get_cmdline_user_args()[0]=="host"
 var started=Time.get_ticks_msec()
 var sent=false
 var checked=false
 while Time.get_ticks_msec()-started<20000:
  await process_frame
  var m=g.sim
  if g.me<0: continue
  if host and not sent and m.humans.size()==8:
   m.clock=15.
   m.u[0].p=m.shrine.p
   m.u[0].goal=m.shrine.p
   g.issue(3,m.shrine.p)
   sent=true
  if m.humans.size()==8 and m.shrine.progress>0 and m.strikes.size()>0: checked=true
  if m.shrine.owner==0 and checked:
   print("PASS replicated control, delayed strike, capture on ",g.me)
   if host: await create_timer(1.).timeout
   quit()
   return
 push_error("Timed out checking match state")
 quit(1)
