extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 var last=-1
 var captures=[0,0]
 for j in 9000:
  m.tick(.05)
  m.effects.clear()
  var s=m.shrine
  if s.owner!=last and s.owner>=0:
   captures[s.owner]+=1
   print("capture ",m.clock," team ",s.owner)
  last=s.owner
  if j%200==0 and j<1800: print(m.clock," ",m.u[0].p," ",m.u[4].p," progress ",s.progress)
  if m.winner>=0: break
 print("captures ",captures," winner ",m.winner," time ",m.clock)
 quit()
