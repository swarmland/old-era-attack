extends RefCounted

const DECK=3.4
const GATE_SCALE=1.14
const HEIGHT=2.22
const RADIUS=.46

static func deck(tower):
 return DECK*(GATE_SCALE if tower.has("gate") else 1.)

static func staffed(tower):
 return tower.has("crew") and tower.crew.hp>0

static func residents(b):
 return int(b.k=="tower" and staffed(b) and not b.crew.get("starting",false))

# The map's original sentries are part of its starting defenses. Replacements
# are trained citizens and keep their original health and population cost.
static func install(sim):
 for tower in sim.u.values():
  if tower.k!="tower": continue
  var archer=sim.spawn("archer",tower.t,tower.p)
  station(sim,tower,archer)
  tower.crew.starting=true

static func station(sim,tower,archer):
 var crew=archer.duplicate()
 crew.erase("directive")
 crew.p=tower.p
 crew.shield=0.
 crew.hit=0.
 tower.crew=crew
 # The current turn's spatial index can still reference the old ground unit.
 archer.hp=0.
 sim.u.erase(archer.id)
 sim.navigation.routes.erase(archer.id)

static func available(tower,t):
 return tower and tower.t==t and tower.k=="tower" and tower.hp>0 and not staffed(tower)

static func incoming(sim,tower):
 for unit in sim.u.values():
  if unit.k!="archer" or unit.hp<=0 or unit.t!=tower.t: continue
  var d=unit.get("directive",{})
  if d.get("verb",-1)==sim.RTS.GARRISON and d.target==tower.id: return true
 return false

static func dispatch(sim,king,units,tower):
 if not available(tower,king.t) or incoming(sim,tower):
  sim.note(king,"Choose a vacant friendly tower")
  return false
 var nearest=null
 for b in units:
  if b.k!="archer" or not sim.RTS.controls(b,king.t): continue
  if not nearest or b.p.distance_squared_to(tower.p)<nearest.p.distance_squared_to(tower.p): nearest=b
 if not nearest:
  sim.note(king,"Select an archer to staff a tower")
  return false
 sim.RTS.assign(sim,king,nearest,sim.RTS.GARRISON,tower.p,tower.id)
 sim.note(king,"Archer heading to tower")
 return true

static func approach(sim,b,dt,speed):
 var tower=sim.u.get(b.directive.target)
 if not available(tower,b.t):
  b.erase("directive")
  return
 if b.p.distance_to(tower.p)>tower.r+b.r+1.:
  sim.walk(b,tower.p,dt,speed)
  return
 station(sim,tower,b)
 sim.note(sim.u[sim.Roster.king(b.t)],"Tower staffed   ·   Sight and attack active")

static func govern(sim,king,workers):
 if sim.humans.has(king.id): return
 for tower in sim.u.values():
  if not available(tower,king.t) or incoming(sim,tower): continue
  var troops=[]
  for b in sim.u.values():
   if b.k=="archer" and sim.RTS.controls(b,king.t) and not b.has("directive"): troops.append(b)
  if troops.is_empty() and workers>1 and sim.has(king.t,"armory"):
   var worker=sim.Production.conversion_worker(sim,king)
   if not worker or sim.Pop.farming(sim,worker): return
   var id=sim.serial
   if sim.Production.order(sim,king,sim.Production.ARCHER,king.p): troops.append(sim.u[id])
  if troops.size(): dispatch(sim,king,troops,tower)
  return
