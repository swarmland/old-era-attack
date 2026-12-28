extends SceneTree
func _initialize():
 var a=preload("res://.tmp/city/base/match.gd").new()
 var b=preload("res://match.gd").new()
 for i in 6000:
  for m in [a,b]:
   m.tick(.05)
   m.effects.clear()
  if i%100==99:
   if hash([a.u,a.banks,a.shrine,a.strikes,a.crowns,a.raid,a.notices,a.rallies])!=hash([b.u,b.banks,b.shrine,b.strikes,b.crowns,b.raid,b.notices,b.rallies]):
    push_error("Diverged at tick "+str(i))
    quit(1)
    return
 print("PASS 60 matched simulation checkpoints over 6000 ticks")
 quit()
