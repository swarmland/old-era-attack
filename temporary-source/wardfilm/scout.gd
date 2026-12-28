extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 for j in 24000:
  m.tick(.05)
  m.effects.clear()
  if (j<600 and j%40==0) or j%1200==0 or m.winner>=0:
   var s=[]
   for i in [0,1,2,3,7]: s.append([m.u[i].p.round(),round(m.u[i].hp)])
   print(j," ",s," ",m.winner)
  if m.winner>=0: break
 quit()
