extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 m.Bots.draft(m,4)
 m.humans[0]=true
 for i in 16700:
  m.tick(.05)
  m.effects.clear()
  if i%2000==0: print(i," ",m.u.size())
 var f=FileAccess.open("res://.tmp/long.bin",FileAccess.WRITE)
 f.store_var([m.u,m.crowns,m.raid,m.shrine])
 f.close()
 quit()
