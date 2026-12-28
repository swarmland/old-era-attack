extends SceneTree
func _initialize():
 var a=preload("res://.tmp/reuse/original/match.gd").new()
 var b=preload("res://match.gd").new()
 for i in 3600:
  for m in [a,b]:
   m.tick(.05)
   m.effects.clear()
  if i%100==99:
   if hash([a.u,a.banks,a.shrine,a.strikes,a.crowns,a.raid])!=hash([b.u,b.banks,b.shrine,b.strikes,b.crowns,b.raid]):
    push_error("Diverged at tick "+str(i))
    quit(1)
    return
 print("PASS 36 matched simulation checkpoints over 3600 ticks")
 quit()
