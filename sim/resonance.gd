extends RefCounted
const Progress=preload("res://sim/progression.gd")
const Roster=preload("res://sim/roster.gd")
const STONE=Color("ffb369")
const BOLT=Color("ae7aff")
const AURA=5.
const JUMP=6.
const EYE=4.
const BEATS=3
const PERIOD=1.5

# A Dwarf can activate several runes with a single spell. Their circles
# form a union, so standing between five sections never multiplies a heal.
static func anchors(sim,a,p,r):
 var points=[]
 for b in sim.u.values():
  if b.get("summoner",-1)!=a.id or b.hp<=0 or b.k not in ["wall","treant"]: continue
  if b.p.distance_to(p)<=r+b.r: points.append(b.p)
 return points

static func covers(points,p):
 for center in points:
  if center.distance_squared_to(p)<=AURA*AURA: return true
 return false

static func ring(sim,a,q,r):
 var points=anchors(sim,a,q,r)
 for center in points:
  sim.fx(q,center,STONE)
  sim.fx(center,center,STONE,AURA)
 return points

# Every jump needs a fresh visible target. The initial hit set is excluded
# even if a unit dies or leaves sight during the chain.
static func arc(sim,a,start,radius,hits,healing,power):
 if not hits: return
 var origin=start
 var jumps=2
 for b in sim.u.values():
  if b.get("summoner",-1)==a.id and b.k=="treant" and b.hp>0 and b.p.distance_to(start)<=JUMP:
   jumps=4
   sim.fx(b.p,start,BOLT)
   break
 for i in jumps:
  # Blast enlarges the launch circle without consuming jump distance.
  var reach=JUMP+radius if i==0 else JUMP
  var best=null
  var distance=INF
  for b in sim.u.values():
   if hits.has(b.id) or (b.t==a.t)!=healing or not sim.active(b) or sim.solid(b): continue
   var d=origin.distance_squared_to(b.p)
   if d>reach*reach or d>distance or (d==distance and b.id>best.id): continue
   if healing:
    if b.hp>=b.cap: continue
   elif b.t==2 or b.get("shadow_until",0.)>sim.clock or not sim.Warrior.can_contact(sim,a,b) or not sim.visible_to(b,a.t): continue
   best=b
   distance=d
  if not best: break
  hits[best.id]=true
  sim.fx(origin,best.p,Color.AQUAMARINE if healing else BOLT)
  if healing:
   best.hp=minf(best.cap,best.hp+40.)
   best.boost=maxf(best.boost,3.)
   sim.helped(a,best)
  else: sim.hurt(a,best,45.*power)
  origin=best.p

static func storm(sim,a,q,walls):
 sim.windup(a,q,EYE,55.,PERIOD)
 var strike=sim.strikes.back()
 strike.anchors=walls
 strike.beats=BEATS

static func grounded(sim,strike):
 for id in strike.anchors:
  if sim.u.has(id) and sim.u[id].hp>0: return false
 return true

static func thunder(sim,a,strike):
 sim.fx(strike.p,strike.p,BOLT,EYE)
 for id in strike.anchors:
  if sim.u.has(id) and sim.u[id].hp>0: sim.fx(sim.u[id].p,strike.p,BOLT)
 for b in sim.u.values():
  if b.t!=a.t and sim.active(b) and not sim.solid(b) and b.p.distance_squared_to(strike.p)<=EYE*EYE:
   sim.hurt(a,b,strike.damage)
 if strike.beats>1:
  strike.beats-=1
  strike.ends+=PERIOD
  sim.strikes.append(strike)

static func bot(sim,a,enemy,gap):
 if a.spell or enemy.hp<=0: return
 if a.hp<a.cap*.55 and Progress.ready(a,0):
  sim.command(a.id,0,a.p)
  return
 if Progress.ready(a,3) and a.mana>=60 and enemy.id<Roster.SIZE and gap<14.:
  # Put the V just behind the enemy so the follow-up Rift hits its runes.
  var point=enemy.p
  if a.lineage==Roster.Race.DWARF: point+=a.p.direction_to(point)*3.
  sim.command(a.id,3,point)
  if a.spell: return
 if Progress.ready(a,1) and gap<=18.:
  sim.command(a.id,1,enemy.p)
 elif Progress.ready(a,2) and a.mana>=40 and enemy.id<Roster.SIZE:
  var site=sim.Wizard.bot_site(sim,a,enemy)
  if site: sim.command(a.id,2,site.p)
