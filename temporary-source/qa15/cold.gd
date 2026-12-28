extends SceneTree
const M=preload("res://match.gd")
func _initialize():
 var start=Time.get_ticks_usec()
 var m=M.new()
 print("setup ",(Time.get_ticks_usec()-start)/1000.," masks ",m.Vale.Isles.masks.size())
 for i in 300:
  var mask_count=m.Vale.Isles.masks.size()
  start=Time.get_ticks_usec()
  m.tick(.05)
  var us=Time.get_ticks_usec()-start
  if us>10000 or mask_count!=m.Vale.Isles.masks.size(): print("tick ",i," cost ",us/1000.," masks ",mask_count," to ",m.Vale.Isles.masks.size())
  m.effects.clear()
 print(hash([m.u,m.banks,m.shrine,m.strikes]))
 start=Time.get_ticks_usec()
 m.navy.chart()
 print("first harbor ",(Time.get_ticks_usec()-start)/1000.)
 quit()
