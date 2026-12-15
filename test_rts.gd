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
 for team in 2: siege_order(team)
 for team in 2: garrison(team)
 for team in 2: clearance(team)
 for team in 2: contested_farm(team)
 quit(int(errors>0))

func siege_order(t):
 var m=Match.new()
 var king=m.Roster.king(t)
 m.Loadouts.take_seat(m,king,t)
 var fort=m.crowns[1-t].fort
 var keep=m.u[fort.keep]
 var gate=m.u[fort.gate]
 var engine=m.spawn("siege",t,m.Fort.point(1-t,71.))
 m.crowns[t].fort.ready=true
 check(RTS.order(m,king,[engine.id],RTS.ATTACK,keep.p,keep.id),"Can order a visible keep attack")
 m.tick_unit(engine,.05)
 check(keep.hp<keep.cap and gate.hp<gate.cap,"Individual siege attacks split damage with the intact gate")
 # Approach from the flank with a scout spotting the keep.
 engine.p=m.Fort.point(1-t,70.,7.)
 m.spawn("scout",t,m.Fort.point(1-t,68.,1.))
 var wall=RTS.Wall.obstruction(m,engine,keep)
 check(wall!=null,"The existing gate flank covers the angled approach")
 if not wall: return
 var hp=keep.hp
 engine.wait=0.
 m.tick_unit(engine,.05)
 check(wall.hp<wall.cap and keep.hp==hp and engine.directive.target==keep.id,"Individual siege breaches a blocking wall without losing the keep order")
 wall.hp=0
 engine.wait=0.
 m.tick_unit(engine,.05)
 check(keep.hp<hp,"Individual siege resumes the keep attack after the breach")
 # Isolate one uncontested order from defender AI and use real attack timers.
 for step in 1800:
  if m.winner>=0: break
  m.clock+=.05
  m.tick_unit(engine,.05)
 check(m.winner==t and keep.hp==0 and m.u[m.Roster.king(1-t)].hp>0,"The original order can win by siege with the enemy King alive")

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

func clearance(t):
 var m=Match.new()
 var id=m.Roster.king(t)
 m.Loadouts.take_seat(m,id,t)
 m.banks[t]=[500,500,300,100]
 var p=m.Fort.point(t,82,-18*(1-2*t))
 var w=m.u.values().filter(func(b):return b.k=="villager" and b.t==t)[0]
 w.p=p
 var friend=m.spawn("soldier",t,p+Vector2.RIGHT)
 RTS.assign(m,m.u[id],friend,RTS.HOLD,friend.p,-1)
 var plan=RTS.build_plan(m,t,[w],P.ARMORY,p)
 check(plan.error=="" and plan.moves.size()==2 and w.p==p and friend.p==p+Vector2.RIGHT,"Crowded preview leaves units alone")
 var enemy=m.spawn("soldier",1-t,p)
 check(not RTS.build(m,m.u[id],[w],P.ARMORY,p) and w.p==p and m.banks[t][1]==500,"Enemy prevents clearance without cost")
 enemy.hp=0
 check(RTS.build(m,m.u[id],[w],P.ARMORY,p),"Friendly units make space")
 check(w.p==plan.moves.get(w.id) and friend.p==plan.moves.get(friend.id) and friend.directive.p==friend.p,"Hold follows the predicted sidestep")
 var origin=m.spawn("settlement",t,m.Fort.point(t,82,18*(1-2*t)))
 for i in 16: m.spawn("soldier",t,origin.p+Vector2.from_angle(TAU*i/16)*(origin.r+1.6))
 var supply_site=m.u.values().filter(func(b):return b.k=="water" and b.rich)[t]
 for j in 2:
  var carrier=m.spawn("villager",t,supply_site.p)
  carrier.manual=true
  carrier.job=supply_site.id
  m.Fort.harvest(m,carrier,supply_site,1)
 check(P.order(m,m.u[id],P.VILLAGER,Vector2.ZERO,origin) and m.u[m.serial-1].p.distance_to(origin.p)>origin.r+1.61,"Recruit beyond a crowded exit")
 m.spawn("tower",t,origin.p).r=14.
 check(not P.order(m,m.u[id],P.VILLAGER,Vector2.ZERO,origin) and m.banks[t][0]==480 and m.crowns[t].town.food==50,"Sealed exit preserves gold and food")

func garrison(t):
 var m=Match.new()
 var king=m.u[m.Roster.king(t)]
 var gate=m.u[m.crowns[t].fort.gate]
 check(m.Garrison.staffed(gate),"Starting gate comes with a sentry")
 var p=m.Fort.point(t,82,-18*(1-2*t))
 var tower=m.spawn("tower",t,p)
 var near=m.spawn("archer",t,p+Vector2.RIGHT)
 var far=m.spawn("archer",t,p+Vector2.LEFT*6)
 var other=m.spawn("soldier",t,p)
 var hostile=m.spawn("tower",1-t,p+Vector2.UP*10)
 near.hp=37.
 check(not RTS.order(m,king.id,[other.id],RTS.GARRISON,p,tower.id),"Only an archer may staff a tower")
 check(not RTS.order(m,king.id,[near.id],RTS.GARRISON,p,hostile.id),"Cannot station a unit in an enemy tower")
 check(not RTS.order(m,king.id,[near.id],RTS.GARRISON,p,gate.id),"Occupied tower rejects a second sentry")
 check(RTS.order(m,king.id,[far.id,near.id],RTS.GARRISON,p,tower.id) and not far.has("directive"),"Selection sends only the nearest archer")
 check(not RTS.order(m,king.id,[far.id],RTS.GARRISON,p,tower.id),"Tower already expecting a sentry rejects duplicates")
 m.tick_unit(near,.05)
 check(m.Garrison.staffed(tower) and tower.crew.hp==37.,"A wounded archer keeps current health on arrival")
 var n=m.Pop.census(m,t)
 tower.erase("crew")
 check(m.Pop.census(m,t)==n-1,"Losing a trained archer frees one population slot")
 m.Garrison.govern(m,king)
 check(m.Garrison.incoming(m,tower),"Bot King dispatches a replacement to the empty post")
