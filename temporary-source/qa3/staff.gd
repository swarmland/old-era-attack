extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 var m=Match.new()
 var site=m.u.values().filter(func(b):return b.k=="water" and b.rich)[0]
 var w
 for i in 2:
  w=m.spawn("villager",0,site.p)
  w.job=site.id
  w.manual=true
 m.Fort.harvest(m,w,site,12)
 while m.Pop.census(m,0)<15: m.spawn("soldier",0,Vector2.ZERO)
 m.Pop.update(m,0)
 m.RTS.order(m,3,[w.id],m.RTS.HOLD,w.p)
 print("Worker ",w.job," pop ",m.Pop.census(m,0)," stale cap ",m.Pop.capacity(m,0))
 print("Recruited ",m.command(3,20,Vector2.ZERO))
 m.Pop.update(m,0)
 print("After refresh ",m.Pop.census(m,0),"/",m.Pop.capacity(m,0))
 quit()
