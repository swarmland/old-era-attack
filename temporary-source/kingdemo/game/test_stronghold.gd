extends SceneTree
const Match=preload("res://match.gd")
const F=preload("res://stronghold.gd")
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
 check(not f.ready and f.age==0,"Research alone cannot open the castle")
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
 check(f.ready,"Qualified teams can raid without siege buildings")
 m.spawn("armory",0,F.point(0,82,-18))
 m.spawn("academy",0,F.point(0,86,14))
 F.develop(m,0)
 var count=m.serial
 F.develop(m,0)
 check(m.serial==count and not m.has(0,"siege"),"Finishing both buildings never recruits siege")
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
 scout.lineage=m.Roster.Race.ELF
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
 m.command(king.id,m.Cmd.HOME_GUARD,king.p)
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
  a.p=F.point(1,60.,(i-1)*2.)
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
 check(gate.hp==gate.cap-55. and palace.hp==palace.cap-45.,"Gate diverts 55 percent of an incoming keep hit")
 gate.hp=12.
 m.hurt(engine,palace,100.)
 check(gate.hp==0. and palace.hp==palace.cap-133.,"Breach spills excess damage into the keep")
 m.hurt(engine,palace,100.)
 check(palace.hp==palace.cap-233.,"First exposed hit has no gate carryover")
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
 m.humans[3]=true
 m.spawn("armory",0,F.point(0,82,-18))
 m.spawn("academy",0,F.point(0,86,14))
 var site=m.u.values().filter(func(b):return b.get("rich",false))[0]
 var start=m.serial
 var expiry=90.+F.LEASE
 for time in [0.,90.,180.,expiry,270.,4000.]:
  m.clock=time
  if time not in [180.,expiry]: F.harvest(m,{t=0},site,12)
  F.develop(m,0)
  check(f.held==int(time!=expiry) and m.serial==start,"No siege from claims or elapsed time at %ds"%time)
 m.clock+=F.LEASE+1.
 F.develop(m,0)
 m.banks[0]=[80,0,20,0]
 m.crowns[0].town.food=10
 var residents=m.Pop.census(m,0)
 var order=m.Cmd.production(m.Production.SIEGE)
 check(f.held==0 and m.command(3,order,Vector2.ZERO),"Manual siege remains available without a live claim")
 check(m.serial==start+1 and m.RTS.controls(m.u[start],0) and m.Pop.census(m,0)==residents+1,"One order adds one controllable siege unit")
 check(m.banks[0]==[0,0,0,0] and m.crowns[0].town.food==0 and not m.command(3,order,Vector2.ZERO),"Each siege order requires full payment")
 F.harvest(m,{t=0},site,12)
 m.clock+=90.
 F.develop(m,0)
 check(m.serial==start+1,"Training once never starts recurring deployment")
 var delays={1:60,2:61,5:66,9:71,10:72,15:79,20:86,29:99,30:100}
 for level in delays:
  m=Match.new()
  m.clock=1500.
  m.u[4].level=level
  m.hurt(m.u[0],m.u[4],m.u[4].cap)
  check(m.u[4].respawn==delays[level],"Respawn delay at level %d"%level)

# Isolate one uninterrupted engine so the opportunity to enter after a
# breach is measurable independently of escort AI and repairs.
func assault_window(t):
 var m=Match.new()
 m.crowns[t].fort.ready=true
 var f=m.crowns[1-t].fort
 var keep=m.u[f.keep]
 var engine=m.spawn("siege",t,F.point(1-t,69.))
 var breach=0
 var hits=0
 while keep.hp>0 and hits<45:
  m.basic_attack(engine,keep,m.troop_stats(engine),false)
  hits+=1
  if breach==0 and not F.living(m,f.gate):
   breach=hits
   check(keep.hp>keep.cap*.7,"Breach leaves most of the palace standing on side "+str(t))
  m.clock+=engine.wait
 var seconds=(hits-breach)*m.STATS.siege[4]
 check(breach>0 and breach<=13 and keep.hp==0,"Unopposed siege can break the gate and finish on side "+str(t))
 check(seconds>=20 and seconds<=30,"Courtyard window lasts %.1fs for one uninterrupted engine"%seconds)

func breach_orders(t):
 var m=Match.new()
 var enemy=1-t
 var a=m.u[4*t+1]
 var f=m.crowns[enemy].fort
 m.crowns[t].fort.ready=true
 m.u[f.gate].hp=0.
 a.p=F.point(enemy,49.)
 var before=a.p
 var engine=m.spawn("siege",t,F.point(t,61.))
 m.give_order(t,0,F.point(t,F.MUSTER),true)
 m.tick(.05)
 check(m.plan_turn(engine,false,false).guarding,"Recruited siege obeys army recall on side "+str(t))
 check(a.wait>0. and a.p.distance_to(m.u[4*enemy+3].p)<before.distance_to(m.u[4*enemy+3].p),"Ranged raider advances while attacking on side "+str(t))

func sustained_siege(t):
 var m=Match.new()
 var target=m.crowns[1-t].fort
 m.crowns[t].fort.ready=true
 m.u[target.gate].hp=0.
 var keep=m.u[target.keep]
 var engine=m.spawn("siege",t,F.point(1-t,69.))
 engine.hp=9600.
 engine.cap=9600.
 for j in 84: m.tick(.05)
 check(F.bonus_percent(engine,m.clock)==75 and keep.hp==keep.cap-555.,"Siege builds up over three ordinary attacks on side "+str(t))
 var before=keep.hp
 engine.blind=3.
 for j in 65: m.tick(.05)
 check(keep.hp==before-148. and F.bonus_percent(engine,m.clock)==25,"Interrupted engine resumes at base damage on side "+str(t))

func breach_response(t):
 var m=Match.new()
 var enemy=1-t
 var f=m.crowns[t].fort
 var gate=m.u[f.gate]
 var keep=m.u[f.keep]
 var defender=m.u[m.Roster.slot(t,m.Roster.WIZARD)]
 var ally=m.u[m.Roster.slot(t,m.Roster.SHOOTER)]
 var attacker=m.u[m.Roster.slot(enemy,m.Roster.WARRIOR)]
 var king=m.u[m.Roster.king(t)]
 var engine=m.spawn("siege",enemy,F.point(t,69.))
 m.crowns[enemy].fort.ready=true
 m.hurt(engine,keep,100.)
 defender.return_cd=15.
 ally.return_cd=15.
 attacker.return_cd=15.
 king.return_cd=15.
 m.hurt(engine,keep,100.)
 check(defender.return_cd==15. and ally.return_cd==15.,"Sustained pressure does not repeatedly refresh recall")
 gate.hp=10.
 defender.p=Vector2.ZERO
 if t==0: m.hurt(engine,keep,100.)
 else: m.hurt(attacker,gate,100.)
 check(defender.return_cd==0. and ally.return_cd==0. and defender.recall==0.,"Breach restores defender choice during an active alarm")
 check(king.return_cd==15. and attacker.return_cd==15.,"Breach refresh excludes rulers and attackers")
 var plan=m.plan_turn(defender,true,false)
 check(plan.defending_keep and defender.recall==m.RECALL_SECONDS,"Distant wizard still has to channel")
 m.hurt(attacker,defender,10.)
 check(defender.recall==0. and defender.p==Vector2.ZERO,"Enemy damage interrupts breach recall")
 m.command(defender.id,m.Cmd.RECALL,defender.home)
 for i in 60: m.channel(defender,.05)
 m.hurt(engine,keep,100.)
 check(defender.return_cd>0. and F.inside(t,defender.p),"Post-breach siege cannot refresh a spent recall")
 var decoy=m.spawn("soldier",enemy,F.point(t,73.))
 defender.p=F.point(t,75.)
 attacker.p=F.point(t,80.)
 plan=m.plan_turn(defender,true,false)
 m.indexing=true
 for b in m.u.values(): m.index_unit(b)
 var target=m.select_target(defender,m.troop_stats(defender),plan,true,false)
 m.reset_index()
 check(defender.p.distance_to(decoy.p)<defender.p.distance_to(attacker.p) and target==attacker,"Defender prioritizes courtyard raider over nearer decoy")
 check(F.inside(t,plan.destination),"Defender holds inside the broken gate")
 m.clock=f.alarm+1.
 check(not m.plan_turn(defender,true,false).defending_keep,"Courtyard duty ends with the alarm")

func development_pace():
 var m=Match.new()
 var f=m.crowns[0].fort
 var claims=[]
 for b in m.u.values():
  if b.get("rich",false) and claims.size()<F.SITE_LIMIT:
   claims.append(b)
 m.u[0].level=6
 m.u[2].level=6
 check(F.research_eta(f)==-1,"No research countdown until a rich delivery")
 for site in claims: F.harvest(m,{t=0},site,F.LOADS)
 var ages=[]
 for second in range(1,2701):
  m.clock=second
  for site in claims: site.claim_end=m.clock+F.LEASE
  F.develop(m,0)
  if m.Cmd.Invest.unlocked(m,f)>ages.size() and ages.size()<2: ages.append(second)
  if second==1: check(F.research_eta(f)==2265,"Projected completion at full control")
  if f.ready: break
 check(ages==[756,1511],"Three claims unlock Craft and Steel after 12:36 and 25:11")
 check(f.ready and f.held==3 and f.opened==2266,"Three maintained claims unlock assault after 37:46 of research")
 check(f.age==0 and f.picks.is_empty() and f.study==F.RESEARCH and F.research_eta(f)==0,"Research alone never spends or grants an age")
 var sample={supply=1,study=0.,held=0}
 var durations=[]
 for n in 5:
  sample.held=n
  durations.append(F.research_eta(sample))
 check(durations==[4765,3484,2746,2266,2266],"Each maintained claim accelerates research up to three")

func guidance():
 var Guide=preload("res://objective_guide.gd")
 var m=Match.new()
 for t in 2:
  var f=m.crowns[t].fort
  var king=m.u[4*t+3]
  var hero=m.u[4*t]
  var p=Guide.plan(m,king)
  check(p.focus==Guide.SITES and p.counts==["0/2","0/4200","2/12","0%"],"Checklist starts on the first rich harvest")
  check(Guide.plan(m,hero).action!=p.action,"Heroes clear camps while the King sends workers")
  f.sites[10]=true
  check("second" in Guide.plan(m,king).action,"One harvest prompts a different site")
  f.sites[11]=true
  p=Guide.plan(m,hero)
  check(p.focus==Guide.SUPPLIES and p.fractions[Guide.SITES]==1. and "Reclaim" in p.action,"Expired claims retain credit and suggest renewal")
  f.supply=F.LOADS+100
  p=Guide.plan(m,king)
  check(p.focus==Guide.LEVELS and p.counts[Guide.SUPPLIES]=="4200/4200","Extra supplies cap at the requirement")
  check(p.action==Guide.plan(m,m.u[4*t+1]).action and p.action!=Guide.plan(m,m.u[4*t+2]).action,"Only leveling roles are asked to level up")
  hero.level=6
  m.u[4*t+2].level=6
  f.held=3
  f.study=F.RESEARCH*.5
  p=Guide.plan(m,hero)
  check(p.focus==Guide.RESEARCH and p.counts[Guide.RESEARCH]=="50%" and p.fractions.count(1.)==3,"Research remains after all three other goals")
  check("18:53" in Guide.detail(m,hero,p.focus),"Research details use current claims")

func nearby_camps(t):
 var m=Match.new()
 var origin=F.point(t,F.MUSTER)
 var toward=Vector2.RIGHT*(1-2*t)
 var distant=m.spawn("tree",2,origin+toward*100.)
 var spring=m.spawn("water",2,origin+toward*60.)
 var close=m.spawn("gold",2,origin+toward*32.)
 for site in [distant,spring,close]: site.rich=true
 F.plan(m,t)
 var jobs=[]
 for b in m.u.values():
  if b.k=="villager" and b.t==t: jobs.append(b.job)
 check(jobs.has(spring.id) and jobs.has(close.id) and not jobs.has(distant.id),"Bot secures water and the nearer clear camp on side %d"%t)

 for i in 2: m.spawn("villager",t,origin)
 F.plan(m,t)
 var at_spring=m.u.values().filter(func(b):return b.k=="villager" and b.t==t and b.job==spring.id)
 check(at_spring.size()==2,"A bot pairs workers at its captured spring")

func _initialize():
 for t in 2: nearby_camps(t)
 guidance()
 development_pace()
 for t in 2: assault_window(t)
 for t in 2: breach_response(t)
 for t in 2: sustained_siege(t)
 for t in 2: breach_orders(t)
 siege_supply()
 combat_raid()
 economy()
 for t in 2: raid(t)
 quit(failures)
