extends RefCounted
const Roads=preload("res://causeways.gd")
const Isles=preload("res://archipelago.gd")
const Roster=preload("res://roster.gd")
const Guardians=preload("res://.tmp/opt/guardians.gd")

# The renderer, tactical map and movement simulation share these coordinates.
const RESOURCES=["Gold","Wood","Stone","Water"]
const LIMIT=Isles.LIMIT
const EXTENT=Isles.EXTENT
const RIVER_WIDTH=2.35
const GATHER_RANGE=3.5
const REST=24.
const BRIDGE=2.85
const FORD=3.2

static func river_x(z):
 return 1.45*sin(z*.24)

static func trail_z(x):
 return 15.*(1.-smoothstep(9.,69.,absf(x)))

static func crossing(z):
 return absf(z)<=BRIDGE or absf(absf(z)-15.)<=FORD

static func submerged(p):
 return p.y<60. and p.y>-32. and not crossing(p.y) and absf(p.x-river_x(p.y))<RIVER_WIDTH

static func speed(p):
 if submerged(p): return .62
 if Roads.on_trail(p): return 1.12
 if absf(p.x)<69 and absf(absf(p.y)-trail_z(p.x))<1.55: return 1.12
 return 1.

static func setup(site):
 var stock=90 if site.k=="tree" else 180
 site.merge({stock=stock,capacity=stock,ready_at=0.,rich=false,guards=[],owner=-1,claim_end=0.})

static func populate(sim):
 for t in 2:
  var sign_x=1-2*t
  sim.crowns[t].fort.keep=sim.spawn("palace",t,sim.Fort.point(t,sim.Fort.KEEP)).id
  for z in [-9,9]:
   sim.spawn("tower",t,Isles.offset(t)+Vector2(-65*sign_x,z*sign_x))
   sim.spawn("villager",t,Isles.offset(t)+Vector2(-70*sign_x,z*sign_x))
   sim.spawn("soldier",t,Isles.offset(t)+Vector2(-64*sign_x,z*.5*sign_x))
  # Deep deposits are paired by half-turn, including their guardian patrols.
  for i in 4:
   var p=[Vector2(-23,-14),Vector2(-14,9),Vector2(-21,18),Vector2(-9,-21)][i]*sign_x
   var site=sim.spawn(sim.SITES[i],2,p)
   site.rich=true
   site.stock=300
   site.capacity=300
   for j in 1+i%3:
    var g=sim.spawn("guard",2,p+Vector2.from_angle(j*2.1)*3.4*sign_x)
    Guardians.setup(g,site,i,j)
  for p in [Vector2(-39,16),Vector2(-44,-14),Vector2(-21,5),Vector2(-10,-7),Vector2(-16,-22),Vector2(-31,-20),Vector2(-10,23)]:
   for j in 3: sim.spawn("tree",2,(p+Vector2(j*2.4,j%2*2))*sign_x)
  sim.spawn("mountain",2,Vector2(-6,7)*sign_x)
 for t in 2:
  sim.Fort.install(sim,t)
  var side=1-2*t
  for p in [Vector2(-52,27),Vector2(-45,-25),Vector2(-27,41),Vector2(-17,-44),Vector2(-80,30),Vector2(-72,-28)]:
   for j in 3: sim.spawn("tree",2,(Isles.offset(t) if p.x<=-70 else Vector2.ZERO)+(p+Vector2(j*2.6,j%2*2))*side)
  for i in 4:
   var p=[Vector2(-46,18),Vector2(-47,-17),Vector2(-30,-32),Vector2(-23,33)][i]*side
   var site=sim.spawn(sim.SITES[i],2,p)
   site.rich=true
   site.stock=300
   site.capacity=300
   for j in 2:
    var g=sim.spawn("guard",2,p+Vector2.from_angle(j*2.1)*3.4*side)
    Guardians.setup(g,site,i,j)
  for i in 4:
   sim.spawn(sim.SITES[i],2,Isles.offset(t)+Vector2(-69-i*4,16 if i%2 else -16)*side)
 for sign_x in [1,-1]:
  sim.spawn("gold",2,Vector2(-35,-15)*sign_x)
  sim.spawn("gold",2,Vector2(16*sign_x,-46))
  sim.spawn("gold",2,Vector2(16*sign_x,46))
  sim.spawn("mountain",2,Vector2(-32,10)*sign_x)
  sim.spawn("water",2,Vector2(-48,14)*sign_x)

 frontier(sim)

# Each region has a fixed stock budget, independent of decoration density.
const BUDGET=[35000,1350,1350,2800,2800,6700]
const CLUSTERS=[
 [0,[-35,193,-120,91,-81,164,-181,149,34,124,84,180,125,82,157,4,194,152,246,67,319,130,254,-59,262,183,61,-39,185,-63]],
 [3,[-475,-6,-426,-44,-373,-60,-438,15]],
 [4,[-52,-305,24,-323,115,-315,183,-305]],
 [5,[-499,-324,-457,-340,-423,-305,-373,-332,-470,-284,-404,-355]]
]

# Matched approaches from the two capitals, off the trails. Add these after
# scattering the existing clusters so the seeded scenery stays in place.
const EXTRA_SPRINGS=[
 Vector2(-225,176),Vector2(258,-104),
 Vector2(-144,42),Vector2(139,-52),
 Vector2(-326,-5),Vector2(65,-291)
]

static func frontier_camp(sim,p,kind,count):
 var site=sim.spawn(sim.SITES[kind],2,p)
 site.rich=true
 for i in count:
  Guardians.setup(sim.spawn("guard",2,p+Vector2.from_angle(i*2.1)*3.5),site,kind,i)

static func frontier(sim):
 for span in Isles.SPANS:
  var p=Vector2(span[2],span[3])
  var end=Vector2(span[4],span[5])
  var side=p.direction_to(end).orthogonal()
  for sign_side in [-1,1]:
   if span[0]<=2:
    var tower=sim.spawn("tower",span[0]-1,p+side*5.9*sign_side)
    tower.cap=950.
    tower.hp=tower.cap
   else:
    sim.spawn("guard",2,p+side*2.6*sign_side)
    sim.spawn("guard",2,end+side*2.6*sign_side)
 var rng=RandomNumberGenerator.new()
 rng.seed=4827
 for group in CLUSTERS:
  var points=group[1]
  for j in range(0,points.size(),2):
   var p=Vector2(points[j],points[j+1])
   var kind=(j>>1)%4
   frontier_camp(sim,p,kind,3 if group[0]==Isles.HAVEN else 2)
   for i in (7 if group[0]==Isles.MAIN else 4):
    var q=p+Vector2.from_angle(i*2.4)*rng.randf_range(7.,14.)
    if Isles.region(q)!=group[0] or Isles.bridge(q): continue
    sim.spawn("mountain" if i==0 else "tree",2,q)
 for p in EXTRA_SPRINGS: frontier_camp(sim,p,sim.SITES.find("water"),2)
 var totals=[0,0,0,0,0,0]
 var deposits=[]
 for site in sim.u.values():
  if site.k not in sim.SITES: continue
  var region=Isles.region(site.p)
  totals[region]+=site.capacity
  deposits.append(site)
 var left=BUDGET.duplicate()
 for site in deposits:
  var region=Isles.region(site.p)
  var amount=roundi(float(site.capacity)*left[region]/totals[region])
  totals[region]-=site.capacity
  left[region]-=amount
  site.capacity=amount
  site.stock=amount

static func guarded(sim,site):
 for id in site.guards:
  if sim.u.has(id) and sim.u[id].hp>0: return true
 return false

static func payout(sim,site,team):
 var index=sim.SITES.find(site.k)
 return sim.Kingdoms.yield_for(sim.crowns[team].race,index)+(6 if site.rich else 0)+(2 if sim.Cmd.Invest.TOOLS in sim.crowns[team].fort.picks else 0)

static func refresh(sim,site):
 if site.stock==0 and sim.clock>=site.ready_at:
  site.stock=site.capacity
  site.ready_at=0.

static func closest(sim,p,limit=3.):
 var site=null
 for b in sim.u.values():
  if b.k not in sim.SITES or b.hp<=0: continue
  var d=b.p.distance_to(p)
  if d<limit:
   limit=d
   site=b
 return site

static func auto_assign(sim,worker):
 var distance=INF
 worker.job=-1
 for b in sim.u.values():
  if b.k not in sim.SITES or b.hp<=0 or b.stock==0 or guarded(sim,b): continue
  if b.k=="water" and not b.rich: continue
  var d=worker.p.distance_to(b.p)
  if d<distance:
   distance=d
   worker.job=b.id
 worker.manual=false

static func work(sim,a,dt,rate):
 var start_us=Time.get_ticks_usec()
 var _result=prof_work(sim,a,dt,rate)
 perf["work"]=perf.get("work",0)+(Time.get_ticks_usec()-start_us)
 return _result

static func prof_work(sim,a,dt,rate):
 var site=sim.u.get(a.job)
 if a.cargo>0 or (site and site.hp>0 and site.k=="farm"):
  return sim.Pop.work(sim,a,site,dt,rate)
 if not site or site.hp<=0 or (not a.manual and site.stock==0):
  auto_assign(sim,a)
  site=sim.u.get(a.job)
 if not site: return
 if site.p.distance_to(a.p)>=GATHER_RANGE:
  sim.walk(a,site.p,dt,rate)
  return
 if a.wait>0 or site.stock==0 or guarded(sim,site): return
 var amount=mini(site.stock,payout(sim,site,a.t))
 sim.banks[a.t][sim.SITES.find(site.k)]+=amount
 sim.Fort.harvest(sim,a,site,amount)
 site.stock-=amount
 a.wait=2.
 if site.stock==0:
  if site.get("sapling",false):
   site.hp=0.
   sim.navigation.invalidate()
   return
  site.ready_at=sim.clock+REST
  if sim.humans.has(Roster.king(a.t)):
   sim.note(sim.u[Roster.king(a.t)],RESOURCES[sim.SITES.find(site.k)]+" depleted   ·   Refills in 24s")

static func description(sim,site,team,workers,known):
 var title=("Rich " if site.rich else "")+RESOURCES[sim.SITES.find(site.k)]
 var info=title+"   ·   +%d every 2s"%payout(sim,site,team)
 if not known: return info+"   ·   Outside sight"
 if guarded(sim,site):
  var leader=sim.u.get(site.guards[0])
  var n=Guardians.count(sim,site)
  var danger=Guardians.MOVES[leader.kind] if leader and leader.hp>0 else "Sentinels"
  return info+"   ·   %d %s   ·   %s"%[n,"guard" if n==1 else "guards",danger]
 if site.stock==0: return title+"   ·   Refills in %ds   ·   %d assigned"%[ceili(maxf(0.,site.ready_at-sim.clock)),workers]
 return info+"   ·   %d/%d left   ·   %d assigned"%[site.stock,site.capacity,workers]

static var perf={}
