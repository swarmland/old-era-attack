extends RefCounted

const STEP=3.6
const LIMIT=8
const WOOD=15
const STONE=35
const RADIUS=1.59
const HEALTH=1800
const SECONDS=8.
const TURNS=8

# Encode the snapped direction and length only. The host reconstructs
# every position, checks all footprints and charges for the entire line.
static func shape(start,end):
 var delta=end-start
 var count=clampi(1+roundi(delta.length()/STEP),1,LIMIT)
 return (count-1)*TURNS+posmod(roundi(delta.angle()*TURNS/TAU),TURNS)

# The local cursor can extend an existing line without requiring pixel-perfect
# spacing. The submitted anchor still undergoes normal placement validation.
static func snap(sim,t,p):
 var best=p
 var distance=1.45
 for b in sim.u.values():
  if b.t!=t or b.hp<=0 or (b.k!="rampart" and b.get("blueprint")!="rampart"): continue
  var delta=p-b.p
  if absf(delta.length()-STEP)>distance: continue
  var angle=roundf(delta.angle()*TURNS/TAU)*TAU/TURNS
  var q=b.p+Vector2.from_angle(angle)*STEP
  if q.distance_to(p)<distance:
   best=q
   distance=q.distance_to(p)
 return best

static func install(sim,t):
 for side in [-1,1]:
  # Project from the curtain on either side of the gate. Leave the
  # muster lane and both granary approaches open.
  sim.spawn("rampart",t,sim.Fort.point(t,72.,side*6.)).face=0.
  sim.spawn("rampart",t,sim.Fort.point(t,74.,side*10.8)).face=PI/2

static func location(sim,t,p):
 if sim.clamp_map(p)!=p: return "Choose open land"
 var local=p-sim.Fort.Isles.offset(t)
 if absf(local.x)>=69. and absf(local.x)<=101. and absf(local.y)<13.: return "Keep the castle clear"
 if absf(local.x)>=60. and absf(local.x)<69. and absf(local.y)<5.: return "Leave the gate road open"
 if sim.Rescue.reserved(p,RADIUS): return "Keep the shrine clear"
 if p.distance_to(sim.Fort.point(t,sim.Fort.KEEP))>27.:
  var near=false
  for town in sim.u.values():
   if town.k=="settlement" and town.hp>0 and town.t==t and town.p.distance_to(p)<=27.:
    near=true
    break
  if not near: return "Build near a keep or settlement"
 for i in 8:
  var edge=p+Vector2.from_angle(i*TAU/8.)*RADIUS
  if not sim.Vale.Isles.walkable(edge) or sim.Vale.Isles.bridge(edge): return "Leave shores and bridges clear"
 return ""

static func plan(sim,t,units,start,code):
 var result={points=[],moves={},workers=[],error="",angle=0.}
 if code<0 or code>=LIMIT*TURNS or not start.is_finite():
  result.error="Invalid wall"
  return result
 result.angle=(code%TURNS)*TAU/TURNS
 var count=1+code/TURNS
 for i in count: result.points.append(start+Vector2.from_angle(result.angle)*STEP*i)
 result.workers=sim.RTS.builders(sim,t,units,start)
 if result.workers.is_empty(): result.error="Select a villager"
 elif sim.banks[t][1]<WOOD*count or sim.banks[t][2]<STONE*count: result.error="Insufficient resources"
 if result.error!="": return result
 for p in result.points:
  result.error=location(sim,t,p)
  if result.error!="": return result
  result.error=sim.Production.Space.clear_site(sim,t,p,RADIUS,result.moves,result.points)
  if result.error!="": return result
 return result

static func build(sim,king,units,start,code):
 var line=plan(sim,king.t,units,start,code)
 if line.error!="":
  sim.note(king,line.error)
  return false
 sim.RTS.make_room(sim,line.moves)
 sim.banks[king.t][1]-=WOOD*line.points.size()
 sim.banks[king.t][2]-=STONE*line.points.size()
 var queue=[]
 for p in line.points:
  var site=sim.spawn("foundation",king.t,p)
  site.r=RADIUS
  site.face=-line.angle
  site.merge({blueprint="rampart",progress=0.,duration=SECONDS})
  queue.append(site.id)
 for worker in line.workers:
  sim.RTS.assign(sim,king,worker,sim.RTS.BUILD,start,queue[0])
  worker.directive.pending=queue.slice(1)
 sim.note(king,"Stone wall   ·   %d sections"%queue.size())
 return true

static func advance(sim,worker):
 var task=worker.directive
 var queue=task.get("pending",[])
 while not queue.is_empty():
  var site=sim.u.get(queue.pop_front())
  if not site or site.hp<=0 or site.k!="foundation" or site.t!=worker.t: continue
  task.target=site.id
  task.p=site.p
  sim.navigation.routes.erase(worker.id)
  return
 worker.erase("directive")

# A siege engine normally prioritizes the palace. Breach the nearest
# intervening section before resuming that order.
static func obstruction(sim,a,b):
 var nearest=null
 var best=INF
 for wall in sim.blockers_in(a.p,b.p,STEP*.5):
  if wall.hp<=0 or wall.k!="rampart" or wall.id==b.id or wall.t==a.t: continue
  var d=a.p.distance_squared_to(wall.p)
  if d>=best: continue
  var point=Geometry2D.get_closest_point_to_segment(wall.p,a.p,b.p)
  if point.distance_to(wall.p)>STEP*.5+.01: continue
  nearest=wall
  best=d
 return nearest
