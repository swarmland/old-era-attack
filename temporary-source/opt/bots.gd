extends RefCounted
const Production=preload("res://production.gd")
const Roster=preload("res://roster.gd")
const Cmd=preload("res://commands.gd")

# Only the host chooses the initial kits. Leave them unclaimed so a human
# joining an open seat can still choose a race.
const LINEUPS=[["3101","0212"],["1020","2131"],["2011","1132"],["3230","1021"],["0122","3201"],["2222","3030"]]
const TASKS=["Advance","Shrine","Escort","Rule city","Defend castle","Rally","Clear camp","Storm gate","Dragon raid"]
enum Task { ADVANCE, SHRINE, ESCORT, GOVERN, DEFEND, RALLY, CLEAR, RAID, DRAGON }
const CALL=Cmd.BACKUP
const RALLY=Cmd.RALLY
const RALLY_TIME=14.
const CAMP_TIME=30.
const DURATION=10.
const COOLDOWN=15.

# Sample once per second. Keep only a threat flag for opponents, so a
# retreat into fog cannot drag the responder to an unseen position.
class SiegeRead:
 var threatened=false
 var escort_id=-1

 func observe(sim,t):
  threatened=false
  escort_id=-1
  var keep=sim.Fort.point(t,sim.Fort.KEEP)
  var goal=sim.Fort.point(1-t,sim.Fort.KEEP)
  var best=INF
  for b in sim.u.values():
   if b.k!="siege" or b.hp<=0: continue
   if b.t==t:
    var distance=b.p.distance_squared_to(goal)
    if distance<best:
     best=distance
     escort_id=b.id
   elif b.t==1-t and b.p.distance_to(keep)<=50. and sim.visible_to(b,t):
    threatened=true

 func assign(sim,a,plan):
  var t=a.t
  var gate_up=sim.Fort.living(sim,sim.crowns[1-t].fort.gate)
  var ready=sim.crowns[t].fort.ready
  # A hero already at an open enemy gate commits to the finish.
  if ready and not gate_up and a.p.distance_to(sim.Fort.point(1-t,sim.Fort.FRONT))<=18.: return false
  if threatened:
   a.task=Task.DEFEND
   plan.intercepting=true
   plan.destination=sim.Fort.point(t,sim.Fort.MUSTER)
   if a.p.distance_to(a.home)>60. and a.return_cd<=0 and a.recall<=0:
    sim.command(a.id,Cmd.RECALL,a.home)
   return true
  if not ready or not gate_up or not sim.Fort.living(sim,escort_id): return false
  var engine=sim.u[escort_id]
  # Never abandon the front to meet a new engine back at home.
  if (a.p.x-engine.p.x)*(1-2*t)>14.: return false
  a.task=Task.ESCORT
  plan.screening=true
  plan.destination=engine.p+Vector2(3.,3.)*(1-2*t)
  return true

static func draft(sim,index,swapped=false):
 for team in 2:
  var lineup=LINEUPS[index][1-team if swapped else team]
  for role in Roster.KING:
   var a=sim.u[Roster.slot(team,role)]
   if not a.claimed and not sim.humans.has(a.id): a.lineage=int(lineup[role])
  if not sim.crowns[team].locked: sim.crowns[team].race=int(lineup[Roster.KING])

static func handoff(sim,id,human):
 var a=sim.u[id]
 if a.role==Roster.WIZARD: sim.Wizard.cancel(sim,a)
 release_rally(sim,id)
 if human and a.role==Roster.KING and sim.clock==0.:
  sim.give_order(a.t,0,sim.Fort.point(a.t,sim.Fort.MUSTER),true)
 if human and a.role==Roster.KING and sim.expeditions[a.t]:
  sim.expeditions[a.t]={done=true}
 if human: sim.humans[id]=true
 else: sim.humans.erase(id)
 a.move=Vector2.ZERO
 a.fire=false
 a.scope=false
 if a.role==Roster.SHOOTER:
  a.stance=0
  a.prone=false
  a.buffer_until=-1.
  a.release_fire=false
  if not human and a.weapon in sim.Gear.BOMBS: sim.Shooter.equip(a,sim.Shooter.default_gun(a))
 a.goal=a.p
 a.target=-1
 a.recall=0.
 a.escort=-1
 a.task=Task.GOVERN if a.role==3 else Task.ADVANCE
 for slot in Roster.heroes(a.t):
  var helper=sim.u[slot]
  if helper.escort==id:
   helper.escort=-1
   helper.task=Task.ADVANCE
 if not human and a.role==3:
  for worker in sim.u.values():
   if worker.t==a.t and worker.k=="villager" and worker.get("directive",{}).get("verb",-1)!=sim.RTS.BUILD: worker.erase("directive")
  a.goal=a.home
  sim.give_order(a.t,0,sim.Fort.point(1-a.t,sim.Fort.KEEP),false)

static func available(sim,b):
 return b.role!=3 and b.hp>0 and not sim.humans.has(b.id) and b.escort<0 and b.task!=Task.RALLY and not sim.Rescue.carried(sim,b)

static func helper_for(sim,a,limit=INF):
 var best=null
 var score=INF
 for slot in Roster.heroes(a.t):
  var b=sim.u[slot]
  if not available(sim,b) or b.id==a.id: continue
  var d=b.p.distance_to(a.p)
  if d>limit: continue
  if b.task==Task.SHRINE: d+=25.
  if b.role==2 and a.hp<a.cap*.55: d-=12.
  if d<score:
   best=b
   score=d
 return best

static func assist(sim,a):
 if not sim.humans.has(a.id): return
 if a.call_ready>sim.clock:
  return sim.note(a,"Backup ready in %ds"%ceili(a.call_ready-sim.clock))
 var b=helper_for(sim,a)
 for slot in Roster.heroes(a.t):
  if sim.u[slot].escort==a.id and sim.u[slot].hp>0: b=sim.u[slot]
 if not b: return sim.note(a,"No AI teammate available")
 b.escort=a.id
 b.escort_end=sim.clock+DURATION
 b.task=Task.ESCORT
 a.call_ready=sim.clock+COOLDOWN
 sim.note(a,"AI "+sim.ROLES[b.role].capitalize()+" coming to help")

static func responder_for(sim,team,p):
 var best=null
 var score=INF
 for slot in Roster.heroes(team):
  var b=sim.u[slot]
  if not available(sim,b) or b.recall>0 or rally_order(sim,b)!=null: continue
  var distance=b.p.distance_to(p)
  if b.task==Task.SHRINE and p.distance_to(sim.shrine.p)>sim.SHRINE_RADIUS: distance+=25.
  if distance<score:
   best=b
   score=distance
 return best

# Objectives use public landmarks only. Never reveal a hidden enemy or
# a camp's remaining guards through a teammate's marker.
static func objective(sim,t,p,site):
 if site and site.rich: return sim.Vale.RESOURCES[sim.SITES.find(site.k)]+" camp"
 if p.distance_to(sim.shrine.p)<=sim.SHRINE_RADIUS: return "Shrine"
 if p.distance_to(sim.Dragon.DEN)<=12.: return "Dragon"
 for side in 2:
  if p.distance_to(sim.Fort.point(side,81.))<12.:
   return "Defend castle" if side==t else "Assault castle"
 return "Rally"

# Orders travel only in the calling team's snapshot. A queued worker
# stays on the existing job until every guardian at this site falls.
static func rally(sim,a,p,worker=-1):
 if not sim.humans.has(a.id): return false
 if a.call_ready>sim.clock:
  sim.note(a,"Ready in %ds"%ceili(a.call_ready-sim.clock))
  return false
 release_rally(sim,a.id)
 var site=sim.Vale.closest(sim,p)
 var camp=site.id if site and site.rich else -1
 var name=objective(sim,a.t,p,site)
 var dragon=sim.Dragon.DEN.distance_to(p)<=12. and camp<0
 var helper=responder_for(sim,a.t,p)
 var duration=CAMP_TIME if camp>=0 else RALLY_TIME
 if helper:
  var travel=helper.p.distance_to(p)/sim.STATS[helper.k][1]
  duration=maxf(duration,ceilf(travel*1.45)+(22. if camp>=0 else 5.))
  helper.task=Task.RALLY
 a.call_ready=sim.clock+COOLDOWN
 sim.rallies[a.t][a.id]={p=p,ends=sim.clock+duration,started=sim.clock,helper=helper.id if helper else -1,title=name,dragon=dragon,camp=camp,worker=worker,sent=-1}
 var reply=sim.ROLES[helper.role].capitalize()+" en route" if helper else "Team notified"
 sim.note(a,name+"   ·   "+reply if worker<0 else "Clear camp   ·   Worker queued")
 return true

static func cancel_worker(sim,a,id=-1):
 var order=sim.rallies[a.t].get(a.id)
 if order and (id<0 or order.worker==id): order.worker=-1

static func reserve_for(sim,workers,site):
 var reserve=null
 var best=INF
 for worker in workers:
  if worker.has("directive") or sim.Pop.farming(sim,worker): continue
  var score=worker.p.distance_to(site.p)+(250. if worker.manual else 0.)
  if score<best:
   reserve=worker
   best=score
 return reserve

static func dispatch(sim,caller,order):
 var worker=sim.u.get(order.worker)
 var site=sim.u.get(order.camp)
 if not worker or worker.hp<=0 or not site or site.hp<=0:
  order.worker=-1
  sim.note(sim.u[caller],"Gather cancelled   ·   Worker or site lost")
 elif not sim.Vale.guarded(sim,site):
  if sim.Pop.farming(sim,worker):
   order.worker=-1
   sim.note(sim.u[caller],"Farmer kept   ·   Shift + Q to gather")
   return
  worker.job=site.id
  worker.manual=true
  order.sent=worker.id
  order.worker=-1
  sim.note(sim.u[caller],order.title+" cleared   ·   Worker sent")

static func release_rally(sim,id):
 var orders=sim.rallies[sim.u[id].t]
 if orders.has(id):
  var helper=orders[id].helper
  if helper>=0: sim.u[helper].task=Task.ADVANCE
  orders.erase(id)
 for order in orders.values():
  if order.helper==id: order.helper=-1

static func rally_order(sim,b):
 for order in sim.rallies[b.t].values():
  if order.helper==b.id: return order
 return null

static func plan(sim,team,shrine_due):
 var start_us=Time.get_ticks_usec()
 var _result=prof_plan(sim,team,shrine_due)
 perf["plan"]=perf.get("plan",0)+(Time.get_ticks_usec()-start_us)
 return _result

static func prof_plan(sim,team,shrine_due):
 var start=team*4
 var king=sim.u[start+3]
 if not sim.humans.has(king.id): king.task=Task.GOVERN
 var aided=-1
 for slot in range(start,start+3):
  var b=sim.u[slot]
  if sim.humans.has(slot): continue
  if b.escort>=0:
   if b.hp<=0 or b.escort_end<=sim.clock or sim.u[b.escort].hp<=0 or not sim.humans.has(b.escort):
    b.escort=-1
   else: aided=b.escort
  b.task=Task.ESCORT if b.escort>=0 else Task.ADVANCE
 var covering=false
 var orders=sim.rallies[team]
 if not orders.is_empty():
  for caller in orders.keys():
   var order=orders[caller]
   if order.ends<=sim.clock or not sim.humans.has(caller):
    if order.worker>=0: sim.note(sim.u[caller],"Camp order expired   ·   Worker stayed")
    release_rally(sim,caller)
    continue
   if order.camp>=0 and not sim.u.has(order.camp):
    sim.note(sim.u[caller],"Camp gone   ·   Rally cancelled")
    release_rally(sim,caller)
    continue
   if order.worker>=0: dispatch(sim,caller,order)
   if order.helper>=0 and (sim.u[order.helper].hp<=0 or sim.humans.has(order.helper)): order.helper=-1
   if order.helper<0 and order.camp>=0 and order.ends-sim.clock>4.:
    var replacement=responder_for(sim,team,order.p)
    if replacement: order.helper=replacement.id
   if order.helper<0: continue
   sim.u[order.helper].task=Task.RALLY
   if order.p.distance_to(sim.shrine.p)<=sim.SHRINE_RADIUS: covering=true
 if shrine_due and not covering:
  var preferred=0 if sim.shrine.round%2==0 else 2
  for role in [preferred,2-preferred,1]:
   var runner=sim.u[start+role]
   if sim.humans.has(runner.id):
    if runner.hp>0 and runner.p.distance_to(sim.shrine.p)<=sim.SHRINE_RADIUS: break
    continue
   if available(sim,runner):
    runner.task=Task.SHRINE
    break
 # One nearby companion can peel off the attack to help a wounded player.
 if aided>=0: return
 for slot in range(start,start+4):
  if not sim.humans.has(slot): continue
  var ally=sim.u[slot]
  if ally.hp<=0 or ally.hp>=ally.cap*.4: continue
  var companion=helper_for(sim,ally,16.)
  if companion and companion.task!=Task.SHRINE:
   companion.escort=slot
   companion.escort_end=sim.clock+4.
   companion.task=Task.ESCORT
   # A support bot can spend its opening point to save the player. A
   # disconnected player's build stays untouched.
   if companion.role==Roster.WIZARD and not companion.claimed and companion.points>0 and not companion.ranks[0] and not sim.Arcana.human(companion):
    sim.command(companion.id,sim.Cmd.TRAIN_SKILL,companion.p)
   return

# Recover interrupted work before spending on a new building. A foundation
# reserves its blueprint but never satisfies training requirements.
static func resume_projects(sim,king):
 var pending={}
 var staffed={}
 var projects=[]
 for b in sim.u.values():
  if b.t!=king.t or b.hp<=0: continue
  if b.k=="foundation":
   projects.append(b)
   pending[b.blueprint]=true
  elif b.k=="villager" and b.get("directive",{}).get("verb",-1)==sim.RTS.BUILD:
   staffed[b.directive.target]=true
 for site in projects:
  if staffed.has(site.id): continue
  var worker=sim.RTS.available_builder(sim,king.t,site.p)
  if not worker: break
  sim.RTS.assign(sim,king,worker,sim.RTS.BUILD,site.p,site.id)
 return pending

# Computer rulers use the same prices, placement checks and prerequisites as players.
static func govern(sim,t):
 var king=sim.u[Roster.king(t)]
 if king.hp<=0 or not sim.has(t,"palace"): return
 var race=sim.crowns[t].race
 var sign_x=1-2*t
 var money=sim.banks[t]
 var workers=0
 var farms=0
 for b in sim.u.values():
  if b.t!=t or b.hp<=0: continue
  if b.k=="villager": workers+=1
  if b.k=="farm": farms+=1
 var pending=resume_projects(sim,king)
 if not sim.has(t,"armory"):
  if not pending.has("armory"): Production.order(sim,king,Production.ARMORY,sim.Fort.point(t,82,-18*sign_x))
 elif not sim.has(t,"academy") and not pending.has("academy") and Production.affordable(money,Production.ACADEMY):
  Production.order(sim,king,Production.ACADEMY,sim.Fort.point(t,86,14*sign_x))
 elif not sim.has(t,"stable") and not pending.has("stable") and race==Roster.Race.HUMAN and Production.affordable(money,Production.STABLE):
  Production.order(sim,king,Production.STABLE,sim.Fort.point(t,86,-14*sign_x))
 var f=sim.crowns[t].fort
 if not f.reinforced and money[2]>=140 and money[0]>=120 and sim.clock>360: sim.Fort.reinforce(sim,t)
 sim.Pop.govern(sim,t)
 Cmd.Invest.govern(sim,king)
 sim.Garrison.govern(sim,king)
 if sim.expeditions[t].has("ship"): advance_fleet(sim,t)
 var wave=int(sim.clock/8)
 if workers<6+farms and Production.affordable(money,Production.VILLAGER):
  if Production.order(sim,king,Production.VILLAGER,Vector2.ZERO): workers+=1
 if not sim.has(t,"armory") or workers<4+farms or wave%2==1: return
 if not f.ready and wave%4!=0: return
 var troop=choose_troop(sim,t,race,wave)
 if troop>=0:
  var id=sim.serial
  if Production.order(sim,king,troop,Vector2.ZERO) and troop==Production.SIEGE:
   launch_fleet(sim,king,id)
 elif Production.affordable(money,Production.ARCHER):
  # Count successful fallback orders, since eligible waves are always even.
  troop=Production.ARCHER if sim.fallback_archer[t] else Production.SOLDIER
  if Production.order(sim,king,troop,Vector2.ZERO): sim.fallback_archer[t]=not sim.fallback_archer[t]

static func choose_troop(sim,t,race,wave) -> int:
 if (race==Roster.Race.DWARF or wave%3==0) and Production.prerequisite_error(sim,t,Production.SIEGE)=="":
  return Production.SIEGE
 if race==Roster.Race.HUMAN and wave%3==0 and Production.prerequisite_error(sim,t,Production.CAVALRY)=="":
  return Production.CAVALRY
 var preferred=[Production.SOLDIER,Production.ARCHER,Production.SIEGE][race]
 if race!=Roster.Race.DWARF and Production.affordable(sim.banks[t],preferred): return preferred
 return -1

# Commit one newly trained cart to a flank. Existing ships stay under player control.
static func launch_fleet(sim,king,id):
 var t=king.t
 var fort=sim.crowns[t].fort
 var navy=sim.navy
 if sim.expeditions[t] or fort.age<2 or not fort.ready or sim.humans.has(king.id) or navy.fleet(sim,t): return
 sim.Pop.refresh_supply(sim,t)
 if Production.recruitment_error(sim,t)!="": return
 var cost=navy.COST[Cmd.TRANSPORT-Cmd.SHIPBUILDING]
 var research=[0,0] if fort.get("naval",false) else navy.COST[0]
 for i in 2:
  if sim.banks[t][i]<cost[i]+research[i]: return
 if not fort.get("naval",false): navy.order(sim,king,Cmd.SHIPBUILDING,king.p)
 var ship=navy.order(sim,king,Cmd.TRANSPORT,king.p)
 if not ship: return
 var dock=ship.p+Vector2.LEFT*7.*(1-2*t)
 sim.expeditions[t]={ship=ship.id,engine=id,dock=dock,until=sim.clock+48.}

static func advance_fleet(sim,t):
 var trip=sim.expeditions[t]
 var ship=sim.u.get(trip.ship)
 if not ship or ship.hp<=0:
  sim.expeditions[t]={done=true}
  return
 var navy=sim.navy
 if ship.aboard>0:
  if not navy.routes.has(ship.id):
   navy.transfer(sim,ship)
   if ship.aboard==0: sim.expeditions[t]={done=true}
  return
 var engine=sim.u.get(trip.engine)
 if not engine or engine.hp<=0 or sim.clock>trip.until:
  sim.expeditions[t]={done=true}
  return
 if engine.p.distance_to(ship.p)>navy.REACH: return
 if navy.transfer(sim,ship)>0:
  trip.erase("engine")
  navy.sail(ship,sim.Fort.point(1-t,88.,-41.*(1-2*t)),[])

static var perf={}
