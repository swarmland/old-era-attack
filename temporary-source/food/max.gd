extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 var town=m.crowns[0].town
 m.humans[3]=true
 for b in m.u.values():
  if b.k=="water" and b.rich: m.Fort.harvest(m,{t=0},b,12)
 m.banks[0]=[3000,5000,600,3000]
 town.idle=144
 m.Pop.update(m,0)
 for i in 9: m.Pop.govern(m,0)
 var fields=[]
 for b in m.u.values():
  if b.k=="farm" and b.t==0: fields.append(b)
 print("fields ",fields.size())
 var workers=[]
 for field in fields:
  var a=m.spawn("villager",0,Vector2(-68,0))
  a.job=field.id
  a.manual=true
  workers.append(a)
 town.idle=150-m.Pop.census(m,0)+town.idle
 town.food=600
 for step in 1800:
  m.clock+=.05
  if step%20==0: m.Pop.update(m,0)
  for a in workers: m.Vale.work(m,a,.05,4.)
 print(town)
 for a in workers: print("Farm ",m.u[a.job].p," crop ",m.u[a.job].crop," worker ",a.p," carrying ",a.cargo)
 quit()
