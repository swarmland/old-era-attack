extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 for extra in [0,64,260]:
  var m=Match.new()
  for i in extra:
   m.spawn("soldier",i%2,Vector2(6+i%10,(i/10)-6)*(1-2*(i%2)))
  var samples=[]
  var total=0
  for step in 160:
   var start=Time.get_ticks_usec()
   m.tick(.05)
   var us=Time.get_ticks_usec()-start
   samples.append(us)
   total+=us
   m.effects.clear()
   if step%20==19: print("State ",hash([m.u,m.banks,m.shrine,m.strikes]))
  samples.sort()
  print(extra," mean ",total/160000.," p95 ",samples[151]*.001)
 quit()
