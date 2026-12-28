extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 var t=int(OS.get_cmdline_user_args()[0])
 m.crowns[0].race=t
 m.crowns[1].race=(t+1)%3
 for j in 10000:
  m.tick(.05)
  m.effects.clear()
  if j%1000==0:
   var r=[]
   for a in m.u.values():
    if a.job==-2: r.append([a.t,int(a.p.x),int(a.hp)])
   print(int(m.clock)," ",int(m.u[8].hp)," ",int(m.u[48].hp)," kings ",m.u[3].hp," ",m.u[7].hp," units ",m.u.size()," siege ",r)
  if m.winner>=0: break
 print("winner ",m.winner," time ",m.clock)
 quit()
