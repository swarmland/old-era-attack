extends RefCounted
const Isles=preload("res://archipelago.gd")
const Roster=preload("res://roster.gd")
const Cmd=preload("res://commands.gd")

# Team-local x increases toward the back of the keep. Both citadels share
# exactly the same collision, damage permission and progression rules.
const KEEP=88.
const FRONT=74.
const REAR=98.
const WIDTH=9.
const DOOR=3.
const MUSTER=68.
# Research controls the macro game. Keep combat cadence independent.
const RESEARCH=3240.
const BASE_STUDY=.68
const CLAIM_STUDY=.25
const LOADS=4200
const LEVELS=12
const LEASE=100.
const REINFORCE=Cmd.REINFORCE
const WAVE=90.
const ALARM_TIME=18.
const DIVERT=.55
const GUARD_HP=340.
const PRESSURE_WINDOW=3.
const PRESSURE_STEP=.25
const PRESSURE_LIMIT=3
const REQUIRED_SITES=2
const SITE_LIMIT=3

static func supply_factor(held):
 return 0. if held<=0 else 1.-.15*(SITE_LIMIT-mini(held,SITE_LIMIT))

static func engine_health(f,clock):
 return roundf((3200.+clampf((clock-f.opened)*10.,0.,6400.))*supply_factor(f.held))

# Each engine keeps its own streak. Expose the next hit to both HUDs.
static func next_pressure(engine,clock):
 if clock>engine.get("pressure_until",-1.): return 0
 return mini(PRESSURE_LIMIT,engine.pressure+1)

static func bonus_percent(engine,clock):
 return roundi(100.*PRESSURE_STEP*next_pressure(engine,clock))

# An intact gate absorbs part of each siege hit. The final hit spills
# through so even a nearly destroyed gate only absorbs its remaining HP.
static func intercept(sim,a,keep,damage):
 var id=sim.crowns[keep.t].fort.gate
 if not living(sim,id):
  a.pressure=next_pressure(a,sim.clock)
  a.pressure_until=sim.clock+PRESSURE_WINDOW
  return damage*(1.+PRESSURE_STEP*a.pressure)
 var gate=sim.u[id]
 var absorbed=minf(gate.hp,damage*DIVERT)
 sim.hurt(a,gate,absorbed)
 return damage-absorbed

static func point(t,x,z=0.):
 return Isles.offset(t)+Vector2(x*(2*t-1),z)

static func create():
 return {sites={},supply=0,study=0.,age=0,picks=[],ready=false,held=0,gate=-1,watch=[],alarm=0.,rally_home=0.,reinforced=false,next_engine=0.,opened=-1.,focus=-1,keep=-1}

static func sentry(sim,t,z):
 var g=sim.spawn("soldier",t,point(t,78.5 if absf(z)<4. else 81.,z))
 g.royal=true
 g.cap=GUARD_HP
 g.hp=g.cap
 sim.crowns[t].fort.watch.append(g.id)

static func install(sim,t):
 var f=sim.crowns[t].fort
 var gate=sim.spawn("tower",t,point(t,FRONT))
 gate.gate=true
 gate.cap=950.
 gate.hp=gate.cap
 f.gate=gate.id
 for z in [-2.5,2.5]: sentry(sim,t,z)

static func reinforce(sim,t):
 var f=sim.crowns[t].fort
 var king=sim.u[Roster.king(t)]
 if f.reinforced: return sim.note(king,"Reserve guard already deployed")
 if sim.banks[t][0]<60 or sim.banks[t][2]<80: return sim.note(king,"Guard needs 60 gold and 80 stone")
 if sim.crowns[t].town.idle<2: return sim.note(king,"Guards need two idle residents")
 sim.crowns[t].town.idle-=2
 sim.banks[t][0]-=60
 sim.banks[t][2]-=80
 f.reinforced=true
 for z in [-5.,5.]: sentry(sim,t,z)
 sim.note(king,"Two royal guards deployed")

static func living(sim,id):
 return sim.u.has(id) and sim.u[id].hp>0

static func guards(sim,t):
 if sim.crowns[t].fort.has("guard_count"): return sim.crowns[t].fort.guard_count
 var n=0
 for id in sim.crowns[t].fort.watch:
  if living(sim,id): n+=1
 return n

static func inside(t,p):
 p-=Isles.offset(t)
 var x=p.x*(2*t-1)
 return x>FRONT and x<REAR and absf(p.y)<WIDTH

static func can_enter(sim,a,t):
 return a.t==t or (a.id<Roster.SIZE and sim.crowns[a.t].fort.ready and not living(sim,sim.crowns[t].fort.gate))

static func constrain(sim,a,q):
 if a.has("royal"):
  q-=Isles.offset(a.t)
  return point(a.t,clampf(absf(q.x),FRONT+1.,KEEP-4.),clampf(q.y,-7.,7.))
 if a.k=="king":
  return a.p
 if maxf(absf(q.x),absf(a.p.x))<FRONT-2.: return q
 var t=1 if q.x>0 else 0
 var offset=Isles.offset(t)
 if absf(q.y-offset.y)>14. or absf(q.x-offset.x)>104. or absf(q.x)<270.: return q
 q-=offset
 var prev=a.p-offset
 var open=can_enter(sim,a,t)
 var r=a.r+.44
 var x=absf(q.x)
 if open and absf(q.y)<DOOR-r and x<REAR-r: return q+offset
 if inside(t,a.p):
  return point(t,clampf(x,FRONT+r,REAR-r),clampf(q.y,-WIDTH+r,WIDTH-r))
 if x<FRONT-r or x>REAR+r or absf(q.y)>WIDTH+r: return q+offset
 if absf(prev.y)>=WIDTH: q.y=signf(prev.y)*(WIDTH+r)
 else: q.x=(2*t-1)*(REAR+r if absf(prev.x)>=REAR else FRONT-r)
 return q+offset

static func permitted(sim,a,b):
 if b.k!="king" and b.k!="palace" and not b.has("gate") and not b.has("royal"): return true
 if a.t not in [0,1] or not sim.crowns[a.t].fort.ready: return false
 if b.k=="palace": return a.k=="siege"
 if b.has("gate"): return (a.id<Roster.SIZE and a.k!="king") or a.k=="siege"
 if a.id>=Roster.SIZE or a.k=="king" or not inside(b.t,a.p): return false
 if living(sim,sim.crowns[b.t].fort.gate): return false
 return b.k!="king" or guards(sim,b.t)==0

static func levels(sim,t):
 return sim.u[Roster.slot(t,Roster.WARRIOR)].level+sim.u[Roster.slot(t,Roster.WIZARD)].level

static func harvest(sim,a,site,amount):
 if not site.rich: return
 var f=sim.crowns[a.t].fort
 f.supply+=amount
 if floori(f.supply/900.)>floori((f.supply-amount)/900.):
  for i in [0,2]: sim.reward(sim.u[4*a.t+i],0,40)
 if not f.sites.has(site.id):
  sim.announce("Secured rich "+sim.Vale.RESOURCES[sim.SITES.find(site.k)],a.t)
  for i in [0,2]: sim.reward(sim.u[4*a.t+i],0,60)
 f.sites[site.id]=true
 site.owner=a.t
 site.claim_end=sim.clock+LEASE

# A human King can call the AI home, but human teammates always choose
# whether to answer. Recall remains interruptible for both.
static func call_home(sim,t):
 var f=sim.crowns[t].fort
 if f.alarm<=sim.clock: return
 f.rally_home=f.alarm
 for id in Roster.heroes(t):
  var ally=sim.u[id]
  if sim.humans.has(ally.id):
   sim.note(ally,"King requests defense   ·   B to recall")
  else:
   sim.Bots.release_rally(sim,ally.id)
   ally.escort=-1

static func refresh_recall(sim,t):
 for id in Roster.heroes(t): sim.u[id].return_cd=0.

# A sustained siege can keep the alarm active from the first hit until
# the gate falls. The single breach gives defenders one last rotation.
static func breach(sim,t):
 refresh_recall(sim,t)
 sim.announce(Roster.TEAMS[t]+" gate breached   ·   B refreshed",t)

static func alarm(sim,t):
 var f=sim.crowns[t].fort
 if f.alarm<=sim.clock:
  sim.announce(Roster.TEAMS[t]+" castle under attack",t)
  refresh_recall(sim,t)
 f.alarm=sim.clock+ALARM_TIME

static func research_rate(f):
 if f.supply<=0: return 0.
 return BASE_STUDY+CLAIM_STUDY*mini(f.held,SITE_LIMIT)

static func research_eta(f):
 if f.study>=RESEARCH: return 0
 var rate=research_rate(f)
 if rate<=0: return -1
 return ceili((RESEARCH-f.study)/rate)

# Called once a second, independent of rendering and network update rate.
static func develop(sim,t):
 var f=sim.crowns[t].fort
 f.held=0
 for id in f.sites:
  var site=sim.u.get(id)
  if site and site.hp>0 and site.owner==t and site.claim_end>sim.clock: f.held+=1
 if not f.ready:
  var before=Cmd.Invest.unlocked(sim,f)
  f.study=minf(RESEARCH,f.study+research_rate(f))
  if Cmd.Invest.unlocked(sim,f)>before:
   sim.announce(Cmd.Invest.TIERS[before]+" research ready   ·   King invests in City (F2)",t)
  if f.study<RESEARCH or f.supply<LOADS or f.sites.size()<REQUIRED_SITES or levels(sim,t)<LEVELS: return
  f.ready=true
  f.opened=sim.clock
  sim.announce("Castle assault unlocked",t)
 if f.held>0 and sim.clock>=f.next_engine and sim.has(t,"academy") and sim.has(t,"armory"):
  f.next_engine=sim.clock+WAVE
  var engine=sim.spawn("siege",t,point(t,MUSTER,0.))
  engine.job=-2
  engine.cap=engine_health(f,sim.clock)
  engine.hp=engine.cap
  sim.announce("Royal siege   ·   %d HP"%int(engine.cap),t)

static func plan(sim,t):
 var f=sim.crowns[t].fort
 var sites=[]
 var workers=[]
 var best=INF
 f.focus=-1
 for b in sim.u.values():
  if b.hp<=0: continue
  if b.t==t and b.k=="villager" and b.cargo==0 and not b.has("directive"):
   var job=sim.u.get(b.job)
   if not job or (job.k!="farm" and (job.k!="water" or job.rich or sim.banks[t][3]>=110)): workers.append(b)
  if not b.get("rich",false) or b.p.x*(2*t-1)<0: continue
  if sim.Vale.guarded(sim,b):
   var dist=b.p.distance_to(point(t,MUSTER))-(15. if b.k=="water" and sim.crowns[t].town.claims==0 else 0.)
   if dist<best:
    best=dist
    f.focus=b.id
  else: sites.append(b)
 if sites.size()>=3 or f.ready: f.focus=-1
 if sim.humans.has(Roster.king(t)) or sites.is_empty(): return
 var assigned={}
 for worker in workers:
  if worker.manual and sim.u.has(worker.job) and sim.u[worker.job].hp>0:
   assigned[worker.job]=true
  else: worker.manual=false
 # Once a spring is staffed, choose nearby clear camps independent of
 # spawn order. Sending a third worker through midfield delays research.
 var needs_water=not sites.any(func(site): return site.k=="water" and assigned.has(site.id))
 var origin=point(t,MUSTER)
 sites.sort_custom(func(a,b): return a.p.distance_squared_to(origin)<b.p.distance_squared_to(origin))
 if needs_water:
  for spring in sites:
   if spring.k=="water":
    sites.erase(spring)
    sites.push_front(spring)
    break
 for site in sites:
  if assigned.has(site.id) or assigned.size()>=SITE_LIMIT: continue
  for worker in workers:
   if worker.manual: continue
   worker.job=site.id
   worker.manual=true
   assigned[site.id]=true
   break
