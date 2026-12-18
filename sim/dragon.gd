extends RefCounted
const Roster=preload("res://sim/roster.gd")

# Host-owned encounter. Only ids, timestamps and numbers travel in snapshots.
const DEN=Vector2(0,-46)
const RADIUS=16.
const BREATH_RADIUS=2.24
# A typical kill should carry Scale through the opening assault.
const WAKE=36.*60.+30.
const WARNING=30.
const RETURN=420.
const SCALE_TIME=300.
const ARMOR=.20
const LOOT=[600,350,300,200]
const FIRE=Color("ff652a")
const NAME="Veyra"
const MAX_BROOD=4

static func create():
 return {id=-1,opens=WAKE,owner=-1,until=0.,brood=[],fight=false,reset=0.,cast=0.,hatch=0.,turn=0,angry=false,warning=false}

static func protected_unit(sim,b):
 return sim.raid.owner==b.t and sim.clock<sim.raid.until and b.k not in sim.BASES and b.k!="wall" and b.k!="siege"

static func awake(sim):
 if sim.raid.has("awake"): return sim.raid.awake
 var id=sim.raid.id
 return sim.u.has(id) and sim.u[id].hp>0

static func hatch(sim,count):
 var r=sim.raid
 for i in mini(count,MAX_BROOD-r.brood.size()):
  var angle=sim.clock*.77+i*PI
  var w=sim.spawn("whelp",2,DEN+Vector2.from_angle(angle)*6.)
  w.phase=angle-sim.clock*.68
  w.wait=1.
  r.brood.append(w.id)
  sim.fx(w.p,w.p,FIRE,1.)

static func height(w,clock):
 return 2.7+.54*sin(clock*2.3+w.phase)

static func clear_den(sim):
 var r=sim.raid
 for id in r.brood:
  if sim.u.has(id): sim.u[id].hp=0
 r.brood.clear()
 for i in range(sim.strikes.size()-1,-1,-1):
  if sim.strikes[i].has("dragon"): sim.strikes.remove_at(i)
 r.fight=false
 r.angry=false
 r.turn=0

static func victory(sim,t):
 var r=sim.raid
 clear_den(sim)
 r.id=-1
 r.opens=sim.clock+RETURN
 r.owner=t
 r.until=sim.clock+SCALE_TIME
 r.warning=false
 for i in LOOT.size(): sim.banks[t][i]+=LOOT[i]
 for id in Roster.members(t):
  sim.note(sim.u[id],"Dragon Scale   ·   20% armor for 5 min")
 sim.announce("Hoard secured   ·   Dragon Scale",t)
 sim.fx(DEN,DEN,Color.GOLD,8.)

static func provoke(sim):
 var r=sim.raid
 r.reset=sim.clock+9.
 if r.fight: return
 r.fight=true
 r.cast=sim.clock+2.
 r.hatch=sim.clock+11.
 hatch(sim,2)

static func update(sim):
 var r=sim.raid
 if r.id<0:
  if sim.clock<r.opens:
   if not r.warning and sim.clock>=r.opens-WARNING:
    r.warning=true
    sim.announce("Dragon wakes in %ds   ·   North"%int(WARNING),2)
   return
  var boss=sim.spawn("dragon",2,DEN)
  boss.face=0.
  r.id=boss.id
  sim.announce("Veyra awakens   ·   North",2)
  sim.fx(DEN,DEN,FIRE,7.)
 elif r.fight and sim.clock>=r.reset:
  clear_den(sim)
  var boss=sim.u[r.id]
  boss.hp=boss.cap
  boss.wait=0.
  boss.blind=0.
  boss.face=0.

static func impact(sim,g,s):
 if g.hp<=0: return
 sim.fx(g.p,s.p,FIRE)
 sim.fx(s.p,s.p,FIRE,s.r)
 for b in sim.opponents_of(2):
  if b.t>=2 or not sim.active(b) or b.p.distance_to(s.p)>s.r+b.r: continue
  sim.hurt(g,b,s.damage)

static func warn(sim,g,p,radius,power,delay):
 sim.strikes.append({source=g.id,p=p,r=radius,damage=power,ends=sim.clock+delay,duration=delay,dragon=true})

static func tick(sim,g,_dt):
 var r=sim.raid
 var target=null
 var best=INF
 var wing=g.k=="whelp"
 if wing:
  var angle=sim.clock*.68+g.phase
  g.p=DEN+Vector2.from_angle(angle)*(6.+sin(angle*3.))
 for b in sim.opponents_of(2):
  if b.t>=2 or not sim.active(b) or sim.solid(b): continue
  if sim.Gear.concealed(b,b.p.distance_to(g.p)) or sim.Gear.obscured(sim.strikes,g.p,b.p): continue
  var reach=RADIUS if r.fight else 9.
  if DEN.distance_squared_to(b.p)>reach*reach: continue
  var dist=g.p.distance_squared_to(b.p)
  if dist<best:
   best=dist
   target=b
 if not target: return
 provoke(sim)
 var delta=target.p-g.p
 g.face=atan2(delta.x,delta.y)
 if wing:
  if g.wait<=0:
   sim.fx(g.p,target.p,FIRE)
   sim.hurt(g,target,12.)
   g.wait=1.6
  return
 if not r.angry and g.hp<=g.cap*.5:
  r.angry=true
  r.hatch=sim.clock
  sim.fx(DEN,DEN,FIRE,5.)
 if sim.clock>=r.hatch:
  hatch(sim,3 if r.angry else 2)
  r.hatch=sim.clock+(8. if r.angry else 12.)
 if sim.clock>=r.cast:
  if r.turn%2==0:
   # A rolling breath, overlapping at the edges. Step across its path.
   var dir=delta.normalized() if best>.001 else Vector2.DOWN
   for j in 4: warn(sim,g,DEN+dir*(2.5+3.7*j),BREATH_RADIUS,56.,1.25+j*.19)
  else:
   warn(sim,g,DEN,5.6,82.,1.5)
  r.turn+=1
  r.cast=sim.clock+(4. if r.angry else 6.)
  g.wait=2.
 elif g.wait<=0:
  sim.hurt(g,target,25. if best<25. else 18.)
  sim.fx(g.p,target.p,FIRE)
  g.wait=1.25

# Join an ally in the basin or follow an explicit team rally, including
# during castle readiness. Unoccupied teams raid in short windows.
static func seeking(sim,t):
 if not awake(sim) or sim.crowns[t].fort.alarm>sim.clock: return false
 for order in sim.rallies[t].values():
  if order.p.distance_to(DEN)<RADIUS: return true
 for id in Roster.heroes(t):
  if sim.humans.has(id) and sim.u[id].hp>0 and sim.u[id].p.distance_to(DEN)<RADIUS: return true
 return sim.clock-sim.raid.opens<70. and not sim.crowns[t].fort.ready
