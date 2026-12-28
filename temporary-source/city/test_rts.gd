extends SceneTree
const Match=preload("res://match.gd")
const RTS=preload("res://rts.gd")
const P=preload("res://production.gd")
var errors=0

func check(ok,msg):
 if ok: print("PASS ",msg)
 else:
  errors+=1
  push_error(msg)

func _init():
 for team in 2: exercise(team)
 for team in 2: contested_farm(team)
 quit(int(errors>0))

func exercise(t):
 var m=Match.new()
 var id=m.Roster.king(t)
 m.Loadouts.take_seat(m,id,t)
 var king=m.u[id]
 var start=king.p
 m.command(id,m.Cmd.MOVE,start+Vector2.RIGHT)
 m.direct_step(king,start+Vector2.DOWN,.1,5.)
 m.walk(king,start+Vector2.LEFT,.1,5.)
 check(king.p==start and king.goal==start and not m.Cmd.allowed(3,m.Cmd.MOVE),"Stationary King")
 var workers=m.u.values().filter(func(b):return b.t==t and b.k=="villager")
 var w=workers[0]
 var soldier=m.u.values().filter(func(b):return b.t==t and b.k=="soldier" and not b.has("royal"))[0]
 var ids=PackedInt32Array([w.id])
 for invalid in [[id],[id-1],[w.id,w.id],[soldier.id,1-t],[999999]]:
  check(not RTS.order(m,id,invalid,RTS.HOLD,start),"Reject invalid selection "+str(invalid))
 check(not RTS.order(m,id-1,ids,RTS.MOVE,start),"Hero cannot command villagers")
 var field=m.u.values().filter(func(b):return b.t==t and b.k=="farm")[0]
 check(RTS.order(m,id,ids,RTS.WORK,field.p,field.id) and w.job==field.id and workers[1].job!=field.id,"Direct farm assignment")
 var dest=w.p+Vector2(0,2)
 check(RTS.order(m,id,ids,RTS.MOVE,dest),"Selected villager movement")
 for i in 16: m.tick_unit(w,.05)
 check(w.p.distance_to(dest)<.7 and w.directive.verb==RTS.HOLD,"Arrive and hold without auto retasking")
 var enemy=m.spawn("soldier",1-t,soldier.p+Vector2.RIGHT)
 check(RTS.order(m,id,[soldier.id],RTS.ATTACK,enemy.p,enemy.id),"Target enemy")
 m.tick_unit(soldier,.05)
 check(enemy.hp<enemy.cap,"Direct attack uses troop combat")
 enemy.p=m.u[m.Roster.king(1-t)].p
 m.tick_unit(soldier,.05)
 check(soldier.directive.verb==RTS.HOLD,"Lose target in fog")
 m.banks[t]=[500,500,300,100]
 var p=m.Fort.point(t,82,-18*(1-2*t))
 check(m.command(id,m.Cmd.FARM,p) and m.u[m.serial-1].k=="foundation","Human building needs labor")
 var site=m.u[m.serial-1]
 var builder=workers[1]
 check(builder.has("directive") and site.progress==0 and m.banks[t][1]==455,"Idle builder dispatched and paid once")
 for i in 400:
  m.navigation.begin_turn()
  m.tick_unit(builder,.05)
  if site.hp<=0: break
 check(site.hp==0 and m.u[m.serial-1].k=="farm" and builder.job==m.serial-1,"Builder walks to site and farms on completion")
 var town=Vector2(-64,14)*(1-2*t)
 w.p=town+Vector2(4,0)
 check(RTS.order(m,id,ids,RTS.BUILD,town,-1,RTS.SETTLE),"Scout and settle open land")
 if m.u[m.serial-1].k!="foundation": return
 var project=m.u[m.serial-1]
 m.tick_unit(w,.1)
 m.hurt(m.u[m.Roster.king(1-t)],project,100)
 var remaining=project.hp/project.cap
 check(remaining>0. and remaining<1.,"Foundation can be damaged")
 var progress=project.progress
 RTS.order(m,id,ids,RTS.HOLD,town)
 m.tick_unit(w,.1)
 check(progress>0 and project.progress==progress and not m.has(t,"settlement"),"Unstaffed construction pauses")
 check(RTS.order(m,id,ids,RTS.WORK,town,project.id),"Resume construction")
 for i in 450:
  if project.hp<=0: break
  m.tick_unit(w,.05)
 var hall=m.u[m.serial-1]
 check(hall.k=="settlement" and m.banks[t][1]==330,"Settlement completes once")
 if hall.k!="settlement": return
 check(is_equal_approx(hall.hp/hall.cap,remaining),"Construction preserves damage through pause and completion")
 check(RTS.order(m,id,[hall.id],RTS.RALLY,w.p) and RTS.order(m,id,[hall.id],RTS.TRAIN,town,-1,P.VILLAGER),"Set rally and recruit locally")
 var new_unit=m.u[m.serial-1]
 check(new_unit.p.distance_to(town)<6 and new_unit.get("directive",{}).get("p")==w.p,"Local muster follows rally")
 check(RTS.order(m,id,ids,RTS.BUILD,town+Vector2(0,8),-1,P.TOWER),"Extend construction radius")
 var ship=m.spawn("transport",t,town+Vector2(8,0))
 check(m.navy.transfer(m,ship)==0,"Transport leaves active builders and moving workers alone")
 RTS.order(m,id,ids,RTS.HOLD,w.p)
 check(m.navy.transfer(m,ship)==1 and not m.u.has(w.id),"Parked worker boards transport")
 check(m.navy.transfer(m,ship)==1 and m.u.has(w.id),"Worker can disembark for expansion")

func contested_farm(t):
 var m=Match.new()
 var p=m.Fort.point(t,82,-18*(1-2*t))
 var builder=m.spawn("villager",t,p+Vector2(3.5,0))
 var attacker=m.spawn("villager",1-t,p-Vector2(3.5,0))
 check(RTS.order(m,m.Roster.king(t),[builder.id],RTS.BUILD,p,-1,P.FARM),"Start contested farm")
 var site=m.u[m.serial-1]
 check(RTS.order(m,m.Roster.king(1-t),[attacker.id],RTS.ATTACK,p,site.id),"Enemy villager attacks foundation")
 for i in 125:
  if site.hp<=0: break
  m.tick_unit(builder,.05)
  m.tick_unit(attacker,.05)
 var field=m.u[m.serial-1]
 check(field.k=="farm" and builder.job==field.id,"Builder starts farming after completion")
 field.crop=20
 m.tick_unit(attacker,.05)
 check(attacker.job!=field.id and attacker.cargo==0 and field.crop==20,"An enemy attacking the foundation never inherits the farm job")
