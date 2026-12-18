extends RefCounted
const Roster=preload("res://sim/roster.gd")
const Fort=preload("res://sim/stronghold.gd")

const Progress=preload("res://sim/progression.gd")
const Cmd=preload("res://sim/commands.gd")
const MIN_DELAY=60.
const MAX_DELAY=100.
const REACH=2.8
const RADIUS=3.8
# Help fallen heroes travel back to the front. Never accelerate the opening rush.
const RETURN_TIME=30.
const RETURN_RADIUS=300.
const FALL=Color("ffd493")
const LIGHT=Color("79ffe2")

static func shrine(team:int) -> Vector2:
 return Fort.point(team,Fort.MUSTER)

static func reserved(p:Vector2,radius:float) -> bool:
 for team in 2:
  if p.distance_to(shrine(team))<RADIUS+radius: return true
 return false

static func delay(hero) -> float:
 # Lock a whole-second deadline on death. Shooters earn gear instead of XP.
 var progress=float(hero.items.size())/Cmd.ITEM_LIMIT if hero.role==Roster.SHOOTER else float(hero.level-1)/(Progress.MAX_LEVEL-1)
 return roundf(lerpf(MIN_DELAY,MAX_DELAY,clampf(progress,0.,1.)))

static func fallen(b) -> bool:
 return b.role!=Roster.KING and b.hp<=0 and b.respawn>0

# The fallen teammate owns the only link. Allies already receive their full
# state through team snapshots. No new entity, vision source or client target.
static func carried(sim,a):
 for id in Roster.heroes(a.t):
  var body=sim.u[id]
  if body.get("carrier",-1)==a.id: return body
 return null

static func nearest(sim,a):
 if a.hp<=0 or a.role==Roster.KING: return null
 var best=null
 var distance=REACH
 for id in Roster.heroes(a.t):
  var b=sim.u[id]
  if not fallen(b) or b.has("carrier"): continue
  var d=a.p.distance_to(b.p)
  if d<=distance:
   distance=d
   best=b
 return best

static func drop(sim,a):
 var b=carried(sim,a)
 if not b: return false
 b.p=a.p
 b.erase("carrier")
 return true

static func die(sim,b):
 b.erase("return_until")
 drop(sim,b)
 if b.role==Roster.KING: return
 b.respawn=delay(b)
 b.respawn_time=b.respawn

static func revive(sim,b):
 b.erase("carrier")
 b.respawn=0.
 b.hit=0.
 b.wait=0.
 b.hp=b.cap
 b.mana=100.
 b.p=sim.arrival_position(b,b.home)
 b.goal=b.p
 b.shield=3.
 b.return_until=sim.clock+RETURN_TIME
 b.move=Vector2.ZERO
 b.fire=false
 b.target=-1
 sim.fx(b.p,b.p,LIGHT,2.)

static func deliver(sim,a,b):
 sim.note(a,"Rescue   ·   %ds saved"%ceili(b.respawn))
 sim.note(b,"Rescued by "+sim.ROLES[a.role].capitalize())
 revive(sim,b)

static func follow(sim,b):
 var a=sim.u[b.carrier]
 b.p=a.p
 if a.hp<=0:
  b.erase("carrier")
 elif a.p.distance_to(shrine(a.t))<=RADIUS:
  deliver(sim,a,b)

static func toggle(sim,a):
 if a.role==Roster.KING or a.hp<=0: return
 if drop(sim,a): return
 if a.blind>0: return
 var b=nearest(sim,a)
 if not b: return sim.note(a,"Move closer to a fallen teammate")
 sim.interrupt(a)
 b.carrier=a.id
 follow(sim,b)

# Run after movement so arrival does not depend on initiative order.
static func update(sim):
 for id in Roster.SIZE:
  var b=sim.u[id]
  if b.hp>0 or not fallen(b): continue
  if b.has("carrier"):
   follow(sim,b)
   continue
  # Nearby idle bots only volunteer for realistic trips. A human taking
  # over the seat can continue the rescue or drop the body normally.
  var home=shrine(b.t)
  var walk_time=b.p.distance_to(home)/5.
  for slot in Roster.heroes(b.t):
   var a=sim.u[slot]
   if not sim.Bots.available(sim,a) or a.task!=sim.Bots.Task.ADVANCE: continue
   if a.blind>0 or a.recall>0 or a.get("recover_at",0.)>sim.clock: continue
   if a.p.distance_to(b.p)>REACH: continue
   var recall=walk_time>sim.RECALL_SECONDS and a.return_cd<=0 and sim.has(a.t,"palace")
   var trip=sim.RECALL_SECONDS if recall else walk_time
   if b.respawn<=trip+.5: continue
   b.carrier=a.id
   follow(sim,b)
   if recall and fallen(b): sim.command(a.id,Cmd.RECALL,home)
   break
