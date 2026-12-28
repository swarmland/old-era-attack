extends SceneTree
const Match=preload("res://.tmp/reuse/original/match.gd")
const F=preload("res://.tmp/reuse/original/stronghold.gd")
var failures=0
func check(ok,what):
 if ok: print("PASS ",what)
 else:
  failures+=1
  push_error(what)

func economy():
 var m=Match.new()
 var f=m.crowns[0].fort
 var rich=[]
 for b in m.u.values():
  if b.get("rich",false): rich.append(b)
 var worker=m.u[10]
 F.harvest(m,worker,m.Vale.closest(m,Vector2(-35,-15)),10000)
 F.develop(m,0)
 check(f.supply==0 and f.study==0,"Local income never unlocks the assault")
 F.harvest(m,worker,rich[0],15)
 F.develop(m,0)
 var rate=f.study
 F.harvest(m,worker,rich[1],15)
 F.develop(m,0)
 check(f.held==2 and f.study-rate>rate,"Holding another deposit accelerates development")
 F.harvest(m,{t=1},rich[1],12)
 F.develop(m,0)
 F.develop(m,1)
 check(f.held==1 and m.crowns[1].fort.held==1,"Harvesting flips site control")
 m.clock=F.LEASE+1
 F.develop(m,0)
 check(f.held==0 and f.sites.size()==2,"Expired sites lose their rate bonus but retain exploration credit")
 f.study=F.RESEARCH
 F.develop(m,0)
 check(not f.ready and f.age==2,"Research alone cannot open the castle")
 f.supply=F.LOADS
 F.develop(m,0)
 check(not f.ready,"Low-level teams cannot start the assault")
 m.u[0].level=6
 m.u[2].level=6
 f.sites.erase(rich[1].id)
 F.develop(m,0)
 check(not f.ready,"A single camp cannot qualify")
 F.harvest(m,worker,rich[1],14)
 F.develop(m,0)
 check(f.ready and f.next_engine==0,"Qualified teams can raid without siege buildings")
 m.spawn("armory",0,Vector2(-82,-18))
 m.spawn("academy",0,Vector2(-86,14))
 F.develop(m,0)
 var count=m.serial
 F.develop(m,0)
 check(m.serial==count and m.u[count-1].job==-2,"A supplied city fields one royal engine per wave")
 var state=bytes_to_var(var_to_bytes([m.u,m.crowns]))
 check(state[1][0].fort.ready and state[0][rich[1].id].owner==0,"Host snapshot includes control and assault status")

func raid(t):
 var m=Match.new()
 var rival=1-t
 var f=m.crowns[rival].fort
 var gate=m.u[f.gate]
 var king=m.u[4*rival+3]
 var attacker=m.u[4*t]
 var ally=m.u[4*rival+2]
 var keep=m.u[f.keep]
 var front=F.point(rival,71.)
 var scout=m.u[4*t+1]
 scout.lineage=m.Kingdoms.Race.ELF
 scout.p=F.point(rival,81.,11.)
 scout.move=Vector2.UP
 m.command(scout.id,3,king.p)
 check(not F.inside(rival,scout.p),"Dash cannot skip the side wall")
 attacker.p=front
 m.hurt(attacker,gate,9999)
 m.hurt(attacker,king,9999)
 m.hurt(m.spawn("siege",t,front),keep,9999)
 check(gate.hp==gate.cap and king.hp==king.cap and keep.hp==keep.cap,"Rush damage denied on side "+str(t))
 for i in 40: m.walk(attacker,king.p,.05,6)
 check(not F.inside(rival,attacker.p),"Sealed gate blocks passage")
 m.crowns[t].fort.ready=true
 attacker.p=F.point(rival,80.,12.)
 for i in 22: m.walk(attacker,king.p,.05,6)
 check(not F.inside(rival,attacker.p),"Side wall blocks even qualified attackers")
 attacker.p=front
 ally.return_cd=20.
 ally.p=Vector2.ZERO
 m.hurt(attacker,gate,9999)
 check(f.alarm>m.clock and ally.return_cd==0,"Gate alarm restores defensive recall")
 m.humans[ally.id]=true
 m.command(king.id,2,king.p)
 check(f.rally_home==f.alarm and ally.recall==0 and m.notices.has(ally.id),"King requests help without moving human players")
 m.command(ally.id,11,ally.p)
 for i in 60: m.channel(ally,.05)
 check(F.inside(rival,ally.p),"Defender can recall directly into the courtyard")
 m.command(king.id,F.REINFORCE,king.p)
 m.command(king.id,F.REINFORCE,king.p)
 check(F.guards(m,rival)==4 and m.banks[rival][2]==5,"Reserve guard can be bought only once")
 m.hurt(attacker,m.u[f.watch[0]],9999)
 check(F.guards(m,rival)==4,"Cannot clear royal guards from outside")
 for i in 22: m.walk(attacker,king.p,.05,6)
 check(F.inside(rival,attacker.p),"Hero walks through the breached gate")
 m.hurt(attacker,king,9999)
 check(king.hp==king.cap,"Royal guard protects the King")
 for id in f.watch: m.hurt(attacker,m.u[id],9999)
 var minion=m.spawn("treant",t,attacker.p)
 minion.summoner=attacker.id
 m.hurt(minion,king,9999)
 check(king.hp==king.cap,"Summons cannot substitute for an infiltrator")
 m.hurt(attacker,king,9999)
 check(m.winner==t and keep.hp==keep.cap,"Regicide wins with an intact keep")

# Start a late-game party at the approach. The opposing heroes stay
# in the field so the stationary defenses must fight the raid alone.
func combat_raid():
 var m=Match.new()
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
 m.command(7,F.REINFORCE,Vector2.ZERO)
 for j in 1200:
  m.tick(.05)
  m.effects.clear()
  if m.winner>=0: break
 check(m.winner==0 and m.u[7].hp==0 and m.u[f.keep].hp==m.u[f.keep].cap,"Equipped raid wins by ordinary combat against reinforced castle")
 check(not m.has(0,"siege") and not F.living(m,f.gate) and F.guards(m,1)==0,"Party breaches the gate and all four guards without siege")

func siege_supply():
 var m=Match.new()
 var f=m.crowns[0].fort
 var foe=m.crowns[1].fort
 var palace=m.u[foe.keep]
 var gate=m.u[foe.gate]
 var engine=m.spawn("siege",0,F.point(1,69.))
 m.hurt(engine,palace,100.)
 check(gate.hp==gate.cap and palace.hp==palace.cap,"Locked siege cannot bypass development through gate diversion")
 f.ready=true
 m.hurt(engine,palace,100.)
 check(gate.hp==gate.cap-40. and palace.hp==palace.cap-60.,"Gate absorbs forty percent of a siege hit")
 gate.hp=12.
 m.hurt(engine,palace,100.)
 check(gate.hp==0. and palace.hp==palace.cap-148.,"Breach spills excess damage into the keep")
 m.hurt(engine,palace,100.)
 check(palace.hp==palace.cap-248.,"First exposed hit has no gate carryover")
 var other=m.spawn("siege",0,F.point(1,69.))
 check(F.bonus_percent(other,m.clock)==0,"Fresh engine starts at base damage")
 for bonus in [25,50,75,75]:
  m.clock+=m.STATS.siege[4]
  var before=palace.hp
  check(F.bonus_percent(engine,m.clock)==bonus,"Next keep hit preview +%d%%"%bonus)
  m.hurt(engine,palace,100.)
  check(before-palace.hp==100.+bonus,"Sustained damage matches the preview")
 var hp=palace.hp
 m.hurt(other,palace,100.)
 check(hp-palace.hp==100.,"Two engines cannot share a streak")
 m.clock+=F.PRESSURE_WINDOW+.05
 hp=palace.hp
 check(F.bonus_percent(engine,m.clock)==0,"Siege bonus expires on interruption")
 m.hurt(engine,palace,100.)
 check(hp-palace.hp==100.,"Returning siege starts over")
 var tower=m.spawn("tower",1,F.point(1,71.))
 m.hurt(engine,tower,100.)
 check(tower.hp==tower.cap-100.,"Keep bonus never applies to other structures")
 m=Match.new()
 f=m.crowns[0].fort
 f.ready=true
 f.opened=0.
 m.spawn("armory",0,Vector2(-82,-18))
 m.spawn("academy",0,Vector2(-86,14))
 var start=m.serial
 F.develop(m,0)
 check(m.serial==start and f.next_engine==0.,"Waves wait for a supply claim")
 var sites=[]
 for site in m.u.values():
  if site.get("rich",false): sites.append(site)
 for i in 4:
  F.harvest(m,{t=0},sites[i],12)
  F.develop(m,0)
  check(F.engine_health(f,0.)==[2240.,2720.,3200.,3200.][i],"Deployment health at %d claims"%(i+1))
 var first=m.u[start]
 check(first.cap==2240. and first.hp==first.cap,"Later captures do not buff a deployed engine")
 m.clock=F.WAVE
 F.develop(m,0)
 check(m.u[start+1].cap==3950.,"Next wave uses current supply and elapsed time")
 m.clock=2.*F.WAVE
 F.develop(m,0)
 check(m.serial==start+2,"Expired supply stops the next deployment")
 F.harvest(m,{t=0},sites[0],12)
 F.develop(m,0)
 check(m.serial==start+3 and f.next_engine==m.clock+F.WAVE,"Recapture resumes one wave without banking missed waves")
 check(F.engine_health(f,4000.)==6720.,"Late royal engine health has a supply-adjusted ceiling")
 var delays={0:8,299:8,300:10,1200:16,2400:18}
 for seconds in delays:
  m=Match.new()
  m.clock=seconds
  m.hurt(m.u[0],m.u[5],999.)
  check(m.u[5].respawn==delays[seconds],"Respawn delay at %ds"%seconds)

func breach_orders(t):
 var m=Match.new()
 var enemy=1-t
 var a=m.u[4*t+1]
 var f=m.crowns[enemy].fort
 m.crowns[t].fort.ready=true
 m.u[f.gate].hp=0.
 a.p=F.point(enemy,49.)
 var before=a.p
 var engine=m.spawn("siege",t,F.point(t,32.))
 engine.job=-2
 m.give_order(t,0,F.point(t,F.MUSTER),true)
 m.tick(.05)
 check(absf(engine.p.x)<32.,"Royal siege keeps marching during army recall on side "+str(t))
 check(a.wait>0. and a.p.distance_to(m.u[4*enemy+3].p)<before.distance_to(m.u[4*enemy+3].p),"Ranged raider advances while attacking on side "+str(t))

func sustained_siege(t):
 var m=Match.new()
 var target=m.crowns[1-t].fort
 m.crowns[t].fort.ready=true
 m.u[target.gate].hp=0.
 var keep=m.u[target.keep]
 var engine=m.spawn("siege",t,F.point(1-t,69.))
 engine.job=-2
 engine.hp=9600.
 engine.cap=9600.
 for j in 84: m.tick(.05)
 check(F.bonus_percent(engine,m.clock)==75 and keep.hp==keep.cap-555.,"Royal engine builds up over three ordinary attacks on side "+str(t))
 var before=keep.hp
 engine.blind=3.
 for j in 65: m.tick(.05)
 check(keep.hp==before-148. and F.bonus_percent(engine,m.clock)==25,"Interrupted engine resumes at base damage on side "+str(t))

func _initialize():
 for t in 2: sustained_siege(t)
 for t in 2: breach_orders(t)
 siege_supply()
 combat_raid()
 economy()
 for t in 2: raid(t)
 quit(failures)
