extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 var m=Match.new()
 var last=Time.get_ticks_msec()
 for j in 36000:
  m.tick(.05)
  m.effects.clear()
  if j%1200==1199 or m.winner>=0:
   print(j," ms ",Time.get_ticks_msec()-last," searches ",m.navigation.searches," routes ",m.navigation.routes.size()," grids ",m.navigation.grids.size()," bodies ",m.u.size())
   last=Time.get_ticks_msec()
  if m.winner>=0: break
 quit()
