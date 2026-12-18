extends RefCounted
const Isles=preload("res://sim/archipelago.gd")
const Production=preload("res://sim/production.gd")
const Roster=preload("res://sim/roster.gd")
const Cmd=preload("res://sim/commands.gd")

const LIMIT=90
const BASE_CAP=15
const PER_SPRING=45
const PERIOD=12.
const SPRING_CREW=2
const HARVEST=20
const BUILD=Cmd.FARM
const FIELD=Production.FARM
const JOBS=Production.JOBS

static func create():
 return {food=60,relief=false,harvest_at=PERIOD,claims=0,staffing={},supplied=0,delivered=0}

static func farming(sim,worker) -> bool:
 var job=sim.u.get(worker.job)
 return worker.cargo>0 or (job and job.k=="farm")

static func resident(b,t):
 return b.t==t and b.hp>0 and (b.k in JOBS or b.k in ["warship","transport"]) and b.life<0

static func census(sim,t):
 var n=0
 for b in sim.u.values():
  if resident(b,t): n+=1
  if b.t==t and b.hp>0: n+=b.get("aboard",0)+sim.Garrison.residents(b)
 return n

static func capacity(sim,t):
 return mini(LIMIT,BASE_CAP+PER_SPRING*sim.crowns[t].town.supplied)

static func spring_bonus(sim,t):
 return mini(PER_SPRING,LIMIT-capacity(sim,t))

static func spring_help(sim,t):
 var gain=spring_bonus(sim,t)
 if gain==0: return "Extra springs back up your water supply."
 return "Staff another spring with %d villagers for +%d capacity."%[SPRING_CREW,gain]

# Only count workers who have arrived. A deposit resting between harvests
# keeps supplying the city as long as the crew and claim remain in place.
static func supply(sim,t,workers):
 var town=sim.crowns[t].town
 var staffing={}
 for id in sim.crowns[t].fort.sites:
  var site=sim.u.get(id)
  if site and site.k=="water" and site.hp>0 and site.owner==t and site.claim_end>sim.clock:
   staffing[id]=0
 for a in workers:
  if not staffing.has(a.job) or a.has("directive") or a.cargo>0: continue
  if a.p.distance_to(sim.u[a.job].p)<sim.Vale.GATHER_RANGE: staffing[a.job]+=1
 town.staffing=staffing
 town.claims=staffing.size()
 town.supplied=0
 for count in staffing.values():
  if count>=SPRING_CREW: town.supplied+=1

# Commands can arrive between economy updates. Recheck only water so a
# recruitment attempt never advances crops, grants food or moves workers.
static func refresh_supply(sim,t):
 var workers=[]
 for b in sim.u.values():
  if b.t==t and b.k=="villager" and b.hp>0: workers.append(b)
 supply(sim,t,workers)

static func farm_count(sim,t):
 var count=0
 for b in sim.u.values():
  if b.t==t and b.hp>0 and (b.k=="farm" or b.get("blueprint","")=="farm"): count+=1
 return count

static func load_food(f,grain=HARVEST):
 return grain+floori(grain*.25) if Cmd.Invest.GRANARIES in f.picks else grain

static func install(sim,t):
 sim.spawn("farm",t,sim.Fort.point(t,67.,17.*(1-2*t)))

static func gate(t,p):
 # The granary receives deliveries at the nearer side of the curtain wall.
 p-=Isles.offset(t)
 return Isles.offset(t)+Vector2(clampf(absf(p.x),76.,96.)*(2*t-1),signf(p.y)*10.5)

static func field_at(sim,t,p):
 var best=3.1
 var field=null
 for b in sim.u.values():
  if b.k=="farm" and b.t==t and b.hp>0 and p.distance_to(b.p)<best:
   best=p.distance_to(b.p)
   field=b
 return field

static func work(sim,a,field,dt,speed):
 if a.cargo>0:
  if a.p.distance_to(a.drop)>1.65:
   sim.walk(a,a.drop,dt,speed)
   return
  var town=sim.crowns[a.t].town
  var grain=load_food(sim.crowns[a.t].fort,a.cargo)
  town.food+=grain
  town.delivered+=grain
  sim.fx(a.p,a.p,Color("ffc65a"),1.4)
  a.cargo=0
  return
 if a.p.distance_to(field.p)>sim.Vale.GATHER_RANGE:
  sim.walk(a,field.p,dt,speed)
 elif field.crop>0:
  a.cargo=mini(HARVEST,field.crop)
  field.crop-=a.cargo
  a.drop=gate(a.t,field.p)

# Right-clicking with a group and pressing Q use the same single route.
# Repeating the order must not pull a second villager off another job.
static func assign_farmer(sim,king,field,workers):
 var chosen=null
 var best=INF
 for worker in workers:
  if worker.k!="villager" or worker.t!=king.t or worker.hp<=0: continue
  var priority=2 if farming(sim,worker) else int(worker.manual or worker.has("directive"))
  var cost=priority*sim.Vale.EXTENT.length()+worker.p.distance_to(field.p)
  if cost<best:
   best=cost
   chosen=worker
 if not chosen: return false
 for b in sim.u.values():
  if b.k=="villager" and b.hp>0 and b.t==king.t and b.job==field.id:
   sim.note(king,"Farm already staffed")
   return true
 sim.RTS.assign(sim,king,chosen,sim.RTS.WORK,field.p,field.id)
 field.staffed=true
 sim.note(king,"Farmer assigned   ·   Automatic deliveries")
 return true

# Keep one carrier per field and respect explicit work orders.
static func staff(sim,t,fields,workers):
 var free=[]
 var covered={}
 var queued=sim.rallies[t].get(Roster.king(t),{}).get("worker",-1)
 # Honor a hand-picked carrier before retaining an automatic one.
 for a in workers:
  if a.id==queued or a.has("directive"): continue
  var field=sim.u.get(a.job)
  if not field or field.hp<=0 or field.k!="farm": continue
  var existing=covered.get(field.id)
  if not existing or (a.manual and not existing.manual): covered[field.id]=a
 for a in workers:
  if a.id==queued or a.has("directive"): continue
  var site=sim.u.get(a.job)
  if site and site.hp>0 and site.k=="farm":
   if is_same(covered.get(site.id),a): continue
   a.job=-1
   a.manual=false
  if not a.manual and a.cargo==0: free.append(a)
 for field in fields:
  field.staffed=covered.has(field.id)
  if field.staffed or free.is_empty(): continue
  var worker=free[0]
  for a in free:
   if a.p.distance_to(field.p)<worker.p.distance_to(field.p): worker=a
  worker.job=field.id
  field.staffed=true
  free.erase(worker)

static func update(sim,t):
 var town=sim.crowns[t].town
 var workers=[]
 var fields=[]
 for b in sim.u.values():
  if b.hp<=0 or b.t!=t: continue
  if b.k=="villager": workers.append(b)
  if b.k=="farm": fields.append(b)
 var harvest=sim.clock>=town.harvest_at
 if not workers.is_empty(): town.relief=false
 if harvest:
  town.harvest_at=(floorf(sim.clock/PERIOD)+1.)*PERIOD
  # A city that lost its final worker can afford to restart its farm.
  if workers.is_empty() and not town.relief and town.food<Production.FOOD:
   town.food=Production.FOOD
   town.relief=true
  for field in fields:
   if field.crop==0: field.crop=HARVEST
 staff(sim,t,fields,workers)
 supply(sim,t,workers)

static func govern(sim,t):
 var farms=farm_count(sim,t)
 if farms*load_food(sim.crowns[t].fort)>census(sim,t)+8: return
 if sim.banks[t][1]<Production.CATALOG[FIELD].cost+35: return
 for spot in [Vector2(67,16),Vector2(72,-21),Vector2(91,16),Vector2(91,-16),Vector2(80,23),Vector2(80,-23),Vector2(97,21),Vector2(97,-21),Vector2(74,21),Vector2(74,-21)]:
  var p=Isles.offset(t)+spot*(2*t-1)
  if Production.placement_error(sim,t,FIELD,p)=="": return Production.order(sim,sim.u[Roster.king(t)],FIELD,p)
