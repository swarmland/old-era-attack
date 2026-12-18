extends RefCounted

const Ranks=preload("res://sim/march_layout.gd")
const Wall=preload("res://sim/masonry.gd")
const P=preload("res://sim/production.gd")
const R=preload("res://sim/roster.gd")
enum { MOVE, MARCH, HOLD, ATTACK, WORK, AUTO, BUILD, TRAIN, RALLY, WALL, GARRISON }
const SETTLE=11
const WOOD=125
const STONE=40
const LIMIT=preload("res://sim/population.gd").LIMIT
const CENTRES=["settlement","armory","stable","academy","palace"]

static func controls(a,t):
 return a and a.hp>0 and a.t==t and a.k in P.JOBS and not a.has("royal") and a.life<0

static func centre(a,t):
 return a and a.t==t and a.hp>0 and a.k in CENTRES

static func settlement_error(sim,t,p,moves={}):
 if not sim.seen(p,t): return "Scout the site first"
 for side in 2:
  if p.distance_to(sim.Fort.point(side,sim.Fort.KEEP))<42.: return "Too close to a castle"
 for b in sim.u.values():
  if b.hp>0 and b.t==t and (b.k=="settlement" or b.get("blueprint","")=="settlement") and b.p.distance_to(p)<32.: return "Too close to another town"
 var error=P.Space.clear_site(sim,t,p,3.,moves)
 if error!="": return error
 for i in 8:
  var q=p+Vector2.from_angle(i*PI/4)*3.
  if not sim.Vale.Isles.walkable(q) or sim.Vale.Isles.bridge(q): return "Leave the shoreline clear"
 return ""

static func available_builder(sim,t,p):
 var worker=null
 var best=INF
 for b in sim.u.values():
  if not controls(b,t) or b.k!="villager" or b.has("directive"): continue
  var cost=b.p.distance_to(p)+(500. if b.manual or sim.Pop.farming(sim,b) else 0.)
  if cost<best:
   worker=b
   best=cost
 return worker

# Both the cursor preview and the authoritative order evaluate this read-only plan.
static func builders(sim,t,units,p):
 var workers=units.filter(func(b):return b.k=="villager")
 if units.is_empty() or (units.size()==1 and centre(units[0],t)):
  var worker=available_builder(sim,t,p)
  if worker: workers.append(worker)
 return workers

static func build_plan(sim,t,units,index,p):
 var workers=builders(sim,t,units,p)
 var item={kind="settlement",cost=WOOD,stone=STONE} if index==SETTLE else P.CATALOG[index]
 var moves={}
 var error=""
 if workers.is_empty(): error="Select a villager to build"
 elif index==SETTLE:
  error=settlement_error(sim,t,p,moves)
  if sim.banks[t][1]<WOOD or sim.banks[t][2]<STONE: error="Need 125 wood and 40 stone"
 else:
  error=P.prerequisite_error(sim,t,index)
  if error=="": error=P.placement_error(sim,t,index,p,moves)
 return {item=item,workers=workers,error=error,moves=moves}

static func build(sim,king,units,index,p):
 var t=king.t
 if index<P.ARMORY or index>SETTLE: return false
 var plan=build_plan(sim,t,units,index,p)
 if plan.error!="":
  sim.note(king,plan.error)
  return false
 make_room(sim,plan.moves)
 var item=plan.item
 var workers=plan.workers
 return start_project(sim,king,t,workers,item,index,p)

static func make_room(sim,moves):
 for id in moves:
  var unit=sim.u[id]
  unit.p=moves[id]
  sim.navigation.routes.erase(id)
  if unit.get("directive",{}).get("verb",-1)==HOLD: unit.directive.p=unit.p

static func start_project(sim,king,t,workers,item,index,p):
 sim.banks[t][1]-=item.cost
 sim.banks[t][2]-=item.stone
 var site=sim.spawn("foundation",t,p)
 site.r=sim.STATS[item.kind][5]
 site.merge({blueprint=item.kind,progress=0.,duration=22. if index==SETTLE else (6. if index==P.FARM else 10.)})
 for b in workers: assign(sim,king,b,BUILD,p,site.id)
 sim.note(king,"Building %s   ·   %d %s"%[P.display_name(item.kind),workers.size(),"worker" if workers.size()==1 else "workers"])
 return true

static func assign(sim,king,b,verb,p,target):
 sim.navigation.routes.erase(b.id)
 if b.k=="villager":
  sim.Bots.cancel_worker(sim,king,b.id)
  b.job=-1
  b.manual=false
 b.erase("directive")
 if verb==AUTO:
  if b.k=="villager": sim.Vale.auto_assign(sim,b)
 elif verb==WORK:
  b.job=target
  b.manual=true
 else:
  b.directive={verb=verb,p=p,target=target}

static func hostile(sim,t,b):
 return b and b.hp>0 and b.t!=t and b.k not in sim.SITES and sim.visible_to(b,t)

# Selection is private to the client. Revalidate every member on every order.
static func order(sim,id,ids,verb,p,target=-1,index=-1):
 if not R.valid(id) or R.role(id)!=R.KING or sim.winner>=0 or sim.u[id].hp<=0: return false
 if ids.size()>LIMIT or not p.is_finite() or p!=sim.clamp_map(p): return false
 var king=sim.u[id]
 var t=king.t
 var units=[]
 var seen={}
 for uid in ids:
  var b=sim.u.get(uid)
  if seen.has(uid) or not (controls(b,t) or centre(b,t)): return false
  seen[uid]=true
  units.append(b)
 if verb==GARRISON: return sim.Garrison.dispatch(sim,king,units,sim.u.get(target))
 if verb==WALL: return Wall.build(sim,king,units,p,index)
 if verb==BUILD: return build(sim,king,units,index,p)
 if units.is_empty(): return false
 var first=units[0]
 if verb==TRAIN:
  if index<0 or index>=P.ARMORY: return false
  if centre(first,t): return P.order(sim,king,index,p,first)
  return false
 if verb==RALLY:
  if units.size()!=1 or not centre(first,t) or not sim.Vale.Isles.walkable(p): return false
  first.rally_point=p
  return true
 if verb not in [MOVE,MARCH,HOLD,ATTACK,WORK,AUTO]: return false
 if verb in [MOVE,MARCH] and not sim.Vale.Isles.walkable(p): return false
 var dest=sim.u.get(target)
 if verb==ATTACK and not hostile(sim,t,dest): return false
 if verb==WORK:
  if not dest or dest.hp<=0: return false
  if dest.k in sim.SITES:
   if sim.Vale.guarded(sim,dest):
    sim.note(king,"Clear the camp first")
    return false
  elif dest.t!=t or dest.k not in ["foundation","farm"]: return false
  if dest.k=="farm": return sim.Pop.assign_farmer(sim,king,dest,units)
  if dest.k=="foundation": verb=BUILD
 var issued=0
 var slots={}
 if verb in [MOVE,MARCH] and units.size()>1:
  var walkers=units.filter(func(unit): return controls(unit,t))
  slots=Ranks.plan(sim,walkers,p)
 for b in units:
  if not controls(b,t): continue
  if verb in [WORK,BUILD] and b.k!="villager": continue
  if verb==ATTACK and not sim.Fort.permitted(sim,b,dest): continue
  assign(sim,king,b,verb,slots.get(b.id,p),target)
  if slots.has(b.id):
   b.directive.anchor=p
   # A small, stable variation in resting stance keeps neighbours distinct.
   var yaw=.21*sin(b.id*2.39) if b.k in ["soldier","archer","cavalry","scout"] else 0.
   b.directive.heading=b.p.direction_to(slots[b.id]).rotated(yaw)
  issued+=1
 if issued==0: sim.note(king,"No eligible units for this order")
 return issued>0

static func construct(sim,b,d,dt,speed):
 var site=sim.u.get(d.target)
 if not site or site.hp<=0 or site.k!="foundation":
  Wall.advance(sim,b)
  return
 if b.p.distance_to(site.p)>site.r+1.35:
  sim.walk(b,site.p,dt,speed)
  return
 b.face=atan2(site.p.x-b.p.x,site.p.y-b.p.y)
 site.progress+=dt/site.duration
 if site.progress<1.: return
 # Damage is proportional because the completed structure has a different cap.
 var remaining=site.hp/site.cap
 site.hp=0
 var building=sim.spawn(site.blueprint,b.t,site.p)
 building.hp=building.cap*remaining
 if building.k=="rampart": building.face=site.face
 sim.fx(site.p,site.p,Color.GOLD,2.)
 var message="Tower empty   ·   Send an archer" if building.k=="tower" else P.display_name(site.blueprint)+" complete"
 sim.note(sim.u[R.king(b.t)],message)
 for worker in sim.u.values():
  if worker.k!="villager" or worker.t!=site.t or worker.hp<=0: continue
  var task=worker.get("directive",{})
  if task.get("verb",-1)!=BUILD or task.target!=site.id: continue
  Wall.advance(sim,worker)
  if building.k=="farm" and not building.staffed:
   worker.job=building.id
   worker.manual=false
   building.staffed=true

static func step(sim,b,dt,speed,stats):
 var d=b.directive
 if d.verb==GARRISON: return sim.Garrison.approach(sim,b,dt,speed)
 if d.verb==BUILD: return construct(sim,b,d,dt,speed)
 var enemy=null
 if d.verb==ATTACK:
  enemy=sim.u.get(d.target)
  if not hostile(sim,b.t,enemy) or not sim.Fort.permitted(sim,b,enemy):
   d.verb=HOLD
   enemy=null
 elif d.verb in [MARCH,HOLD] and b.k!="villager":
  var plan=sim.TurnPlan.new()
  plan.directed=true
  plan.guarding=true
  plan.destination=b.p
  enemy=sim.select_target(b,stats,plan,false,false)
 if enemy:
  var assault=b.k=="siege" and enemy.k=="palace"
  if assault: enemy=sim.siege_target(b,enemy,stats[2])
  var gap=b.p.distance_to(enemy.p)-enemy.r
  if gap<=stats[2] and not sim.Gear.concealed(enemy,gap+enemy.r) and not sim.Gear.obscured(sim.strikes,b.p,enemy.p) and (assault or stats[2]<=6 or not sim.blocked(b,enemy)):
   if b.wait<=0: sim.basic_attack(b,enemy,stats,false)
  elif d.verb!=HOLD: sim.walk(b,enemy.p,dt,speed)
 elif d.verb!=HOLD:
  if b.p.distance_to(d.p)<(.21 if d.has("anchor") else .65):
   d.verb=HOLD
   if d.has("heading") and not d.heading.is_zero_approx(): b.face=atan2(d.heading.x,d.heading.y)
  else: sim.walk(b,d.p,dt,speed)
