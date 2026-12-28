extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 var who=OS.get_cmdline_user_args()[2]
 g.warrior_race=3 if who=="first" else 1
 root.add_child(g)
 var called=false
 var departed=false
 var until=Time.get_ticks_msec()+26000
 while Time.get_ticks_msec()<until:
  await process_frame
  var m=g.sim
  if g.me<0 or m.humans.size()==0: continue
  if who=="first" and m.humans.size()==3 and not called:
   g.issue(14)
   called=true
  if m.u[1].escort==0:
   if who=="first":
    print("PASS network AI accepted backup")
    await create_timer(.45).timeout
    g.reset()
    quit()
    return
   called=true
  if called and not m.humans.has(0) and m.u[0].claimed and m.u[1].escort==-1 and not departed:
   print("PASS bot inherited disconnected Warrior")
   departed=true
  if (departed or who=="second") and m.humans.size()==3 and m.humans.has(0) and m.u[0].lineage==3:
   print("PASS replacement inherited Orc and humans control their characters ",who)
   await create_timer(1. if who=="host" else .4).timeout
   quit()
   return
 push_error("Missing handoff "+who)
 quit(1)
