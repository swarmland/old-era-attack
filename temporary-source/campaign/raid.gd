extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 m.clock=1450.
 m.development=1451.
 m.next_wave=1458.
 m.income=1452.
 m.shrine.opens=1550.
 m.shrine.closes=1580.
 var f=m.crowns[1].fort
 for i in [3,4,5,6,7]:
  m.humans[i]=true
  if i in [4,5,6]:
   m.u[i].p=Vector2(0,-30+i*2)
   m.u[i].goal=m.u[i].p
 for i in 3:
  var a=m.u[i]
  a.p=Vector2(60.,(i-1)*2.)
  a.gold=400
  for j in 18: m.reward(a,0,50)
  for j in 10: m.equip_bot(a)
 m.crowns[0].fort.ready=true
 m.crowns[0].fort.opened=m.clock
 m.command(7,38,Vector2.ZERO)
 for j in 1200:
  m.tick(.05)
  m.effects.clear()
  if j%100==0 or m.winner>=0:
   print(j/20,"s gate=",m.u[f.gate].hp if m.u.has(f.gate) else 0," watch=",m.Fort.guards(m,1)," king=",int(m.u[7].hp)," raid=",m.u[0].p," ",m.u[1].p," ",m.u[2].p," win=",m.winner)
  if m.winner>=0: break
 quit()
