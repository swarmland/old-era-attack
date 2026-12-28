extends RefCounted
const Isles=preload("res://archipelago.gd")
const Production=preload("res://production.gd")
const Roster=preload("res://roster.gd")
const Cmd=preload("res://commands.gd")

# Idle residents live at the castle. Training assigns an existing resident
# to a job. Only a birth (or emergency resettlement) adds to the census.
const LIMIT=120
const PERIOD=12.
const WATER_PER_PERSON=3
const IRRIGATION=3
const HARVEST=20
const BUILD=Cmd.FARM
const FIELD=Production.FARM
const JOBS=Production.JOBS

static func create():
 return {idle=4,food=60,progress=0.,meal=PERIOD,claims=0,losses=0,delivered=0,births=0,hungry=false,seed=71893}

static func farming(sim,worker) -> bool:
 var job=sim.u.get(worker.job)
 return worker.cargo>0 or (job and job.k=="farm")

static func resident(b,t):
 return b.t==t and b.hp>0 and b.k in JOBS and b.life<0 and b.job!=-2

static func census(sim,t):
 var n=sim.crowns[t].town.idle
 for b in sim.u.values():
  if resident(b,t): n+=1
  if b.t==t and b.hp>0: n+=b.get("aboard",0)+sim.Garrison.residents(b)
 return n

static func access(town):
 return mini(LIMIT,15+45*town.claims)

static func capacity(sim,t):
 return mini(access(sim.crowns[t].town),floori(sim.banks[t][3]/float(WATER_PER_PERSON)))

static func irrigation(f):
 return IRRIGATION-int(Cmd.Invest.CANALS in f.picks)

static func plots(town):
 return mini(10,1+3*town.claims)

static func watered(sim,t,n):
 var water=maxi(0,sim.banks[t][3]-ceili(n/10.))
 return mini(plots(sim.crowns[t].town),water/irrigation(sim.crowns[t].fort))

static func pause_reason(index,supply,slots):
 if index<supply: return ""
 return "Claim a spring" if index>=slots else "Gather water"

static func farm_count(sim,t):
 var count=0
 for b in sim.u.values():
  if b.t==t and b.hp>0 and (b.k=="farm" or b.get("blueprint","")=="farm"): count+=1
 return count

static func next_farm(sim,t):
 return pause_reason(farm_count(sim,t),watered(sim,t,census(sim,t)),plots(sim.crowns[t].town))

static func load_food(f,grain=HARVEST):
 return grain+floori(grain*.25) if Cmd.Invest.CANALS in f.picks else grain

static func rate(town,n):
 var surplus=town.food-n
 if surplus<=0: return 0.
 return float(surplus)/(surplus+48.)/6.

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
 if field.get("pause","")!="" and not field.crop:
  sim.note(king,field.pause)
  return false
 sim.RTS.assign(sim,king,chosen,sim.RTS.WORK,field.p,field.id)
 field.staffed=true
 sim.note(king,"Farmer assigned   ·   Automatic deliveries")
 return true

# Each productive field gets a single carrier. Spare builders and farmers
# return to gathering when irrigation stops. A paid harvest can still ship.
static func staff(sim,t,fields,workers):
 var free=[]
 var covered={}
 var water=null
 var bot=not sim.humans.has(Roster.king(t))
 var drawing=false
 var local=null
 var reserve=[]
 var queued=sim.rallies[t].get(Roster.king(t),{}).get("worker",-1)
 # Honor a hand-picked carrier before retaining an automatic one.
 for a in workers:
  if a.id==queued or a.has("directive"): continue
  var field=sim.u.get(a.job)
  if not field or field.hp<=0 or field.k!="farm" or (not field.wet and field.crop==0): continue
  var existing=covered.get(field.id)
  if not existing or (a.manual and not existing.manual): covered[field.id]=a
 for a in workers:
  if a.id==queued or a.has("directive"): continue
  var site=sim.u.get(a.job)
  if site and site.hp>0:
   if site.k=="farm":
    if is_same(covered.get(site.id),a): continue
    a.job=-1
    a.manual=false
   if site.k=="water":
    drawing=true
    if not site.rich: local=a
  if a.cargo==0: reserve.append(a)
  if not a.manual and a.cargo==0: free.append(a)
 # A bot must not wait on a distant, contested spring when the home
 # cistern runs dry. Keep the nearest carrier out of camp assignments.
 var needs_farmer=covered.is_empty() and fields.any(func(field):return field.wet or field.crop>0)
 if local and sim.banks[t][3]<110 and free.size()>int(needs_farmer):
  free.erase(local)
 elif not local and sim.banks[t][3]<110 and (bot or not drawing):
  for b in sim.u.values():
   if b.k=="water" and not b.rich and Isles.region(b.p)==t+1 and b.stock>0:
    water=b
    break
  var pool=reserve if bot else free
  if water and pool.size()>int(needs_farmer):
   var hauler=pool[0]
   for a in pool:
    if a.p.distance_to(water.p)<hauler.p.distance_to(water.p): hauler=a
   hauler.job=water.id
   hauler.manual=false
   free.erase(hauler)
 for field in fields:
  field.staffed=covered.has(field.id)
  if field.staffed or free.is_empty() or (not field.wet and field.crop==0): continue
  var worker=free[0]
  for a in free:
   if a.p.distance_to(field.p)<worker.p.distance_to(field.p): worker=a
  worker.job=field.id
  field.staffed=true
  free.erase(worker)

static func starve(sim,t,people,missing):
 var town=sim.crowns[t].town
 var count=ceili(missing/10.)
 for i in count:
  # One deterministic draw per loss. Idle citizens and deployed units
  # have equal individual risk without consuming the global RNG stream.
  town.seed=(town.seed*48271)%2147483647
  var index=town.seed%(people.size()+town.idle)
  if index>=people.size():
   town.idle-=1
  else:
   var victim=people.pop_at(index)
   victim.hp=0.
   if not sim.u.has(victim.id):
    for id in sim.navy.passengers:
     var manifest=sim.navy.passengers[id]
     if manifest.has(victim):
      manifest.erase(victim)
      sim.navy.sync_manifest(sim.u[id],manifest)
      victim.p=sim.u[id].p
      break
   sim.fx(victim.p,victim.p,Color("d27c55"),1.)
 town.losses+=count
 sim.note(sim.u[Roster.king(t)],"Famine   ·   Lost %d   ·   Deliver food"%count)

static func update(sim,t):
 var town=sim.crowns[t].town
 var bank=sim.banks[t]
 var people=[]
 var workers=[]
 var fields=[]
 town.claims=0
 for b in sim.u.values():
  if b.hp<=0: continue
  if b.k=="water" and b.rich and b.owner==t and b.claim_end>sim.clock: town.claims+=1
  if b.t!=t: continue
  if resident(b,t): people.append(b)
  if sim.Garrison.residents(b): people.append(b.crew)
  if b.k=="transport": people.append_array(sim.navy.passengers.get(b.id,[]))
  if b.k=="villager": workers.append(b)
  if b.k=="farm": fields.append(b)
 var n=town.idle+people.size()
 var meal=sim.clock>=town.meal
 if meal:
  town.meal=(floorf(sim.clock/PERIOD)+1.)*PERIOD
  var missing=maxi(0,n-town.food)
  town.hungry=missing>0
  town.food=maxi(0,town.food-n)
  if missing>0:
   starve(sim,t,people,missing)
   n=town.idle+people.size()
 var supply=watered(sim,t,n)
 var slots=plots(town)
 if meal: bank[3]=maxi(0,bank[3]-ceili(n/10.))
 for i in fields.size():
  var field=fields[i]
  field.pause=pause_reason(i,supply,slots)
  field.wet=field.pause==""
  if meal and field.wet and field.crop==0:
   bank[3]-=irrigation(sim.crowns[t].fort)
   field.crop=HARVEST
 staff(sim,t,fields,workers)
 if n>=capacity(sim,t): return
 town.progress+=rate(town,n)
 if town.progress>=1.:
  town.progress-=1.
  town.idle+=1
  town.births+=1

static func govern(sim,t):
 var town=sim.crowns[t].town
 var farms=farm_count(sim,t)
 if farms>=plots(town) or farms*load_food(sim.crowns[t].fort)>census(sim,t)+8: return
 if sim.banks[t][1]<Production.CATALOG[FIELD].cost+35: return
 for spot in [Vector2(67,16),Vector2(72,-21),Vector2(91,16),Vector2(91,-16),Vector2(80,23),Vector2(80,-23),Vector2(97,21),Vector2(97,-21),Vector2(74,21),Vector2(74,-21)]:
  var p=Isles.offset(t)+spot*(2*t-1)
  if Production.placement_error(sim,t,FIELD,p)=="": return Production.order(sim,sim.u[Roster.king(t)],FIELD,p)
