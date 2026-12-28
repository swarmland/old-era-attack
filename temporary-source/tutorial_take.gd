extends "res://test_menu.gd"
func run():
 seed(110)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 var done=-1
 for frame in 1500:
  await process_frame
  if frame%30==0: print(frame/30,"s lesson ",g.tutorial.step if g.tutorial else -1," pos ",g.sim.u[0].p," hp ",g.sim.u[0].hp)
  match frame:
   84: click(36)
   225: key(KEY_M)
   345: key(KEY_M)
   444: g.issue(10,Vector2(-25,3))
   561: g.issue(1,Vector2(-24,13))
   615: g.issue(10,Vector2(-27,10))
   675: key(KEY_Q)
  if frame>=780 and done<0 and frame%6==0 and g.sim.Bots.helper_for(g.sim,g.sim.u[0]):
   key(KEY_V)
   if g.tutorial.step==g.Tutorial.DONE:
    done=frame
    print("Completed ",frame)
  if done>0:
   if frame==done+120: key(KEY_H)
   if frame==done+132: g.issue(10,Vector2(-19,0))
   if frame==done+207: break
 check(done>0 and g.tutorial==null,"Finished and resumed")
 quit(errors)
