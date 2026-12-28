extends SceneTree
const Match=preload("res://match.gd")
const RTS=preload("res://rts.gd")
func _init():
 var m=Match.new()
 var p=m.Fort.point(0,82,-18)
 var v=m.spawn("villager",0,p+Vector2(3.5,0))
 var enemy=m.spawn("villager",1,p-Vector2(3.5,0))
 print("build ",RTS.order(m,3,[v.id],RTS.BUILD,p,-1,m.Production.FARM))
 var site=m.u[m.serial-1]
 print("attack ",RTS.order(m,7,[enemy.id],RTS.ATTACK,p,site.id))
 for i in 122:
  if site.hp<=0: break
  m.tick_unit(v,.05)
  m.tick_unit(enemy,.05)
 var farm=m.u[m.serial-1]
 print("new farm team ",farm.t," id ",farm.id," enemy team ",enemy.t," job ",enemy.job)
 if farm.k=="farm":
  farm.crop=20
  m.tick_unit(enemy,.05)
  print("enemy cargo ",enemy.cargo," crop ",farm.crop)
 var w=m.spawn("villager",0,Vector2(-64,14))
 var q=Vector2(-64,14)+Vector2(4,0)
 m.banks[0]=[999,999,999,100]
 print("settle ",RTS.order(m,3,[w.id],RTS.BUILD,q,-1,RTS.SETTLE))
 var proj=m.u[m.serial-1]
 if proj.k=="foundation":
  m.hurt(enemy,proj,100)
  print("damaged site ",proj.hp,"/",proj.cap)
  for i in 450:
   if proj.hp<=0: break
   m.tick_unit(w,.05)
  print("finished building ",m.u[m.serial-1].hp,"/",m.u[m.serial-1].cap)
 quit()
