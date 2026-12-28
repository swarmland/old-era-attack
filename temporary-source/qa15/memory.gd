extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 var m=Match.new()
 m.Bots.draft(m,0)
 var start=OS.get_static_memory_usage()
 for i in 14000:
  m.tick(.05)
  m.effects.clear()
  if i%1200==1199:
   var used=OS.get_static_memory_usage()-start
   print("t=",roundi(m.clock)," grids=",m.navigation.grids.size()," extra MB=",used/1000000.," routes=",m.navigation.routes.size())
 m.navigation.invalidate()
 print("After invalidate MB=",(OS.get_static_memory_usage()-start)/1000000.)
 quit()
