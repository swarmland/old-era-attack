extends RefCounted

# A preview and a committed order use the same deterministic clearance plan.
# Never move a hero, a neutral, an enemy, or a unit under forced control.
static func clear_site(sim,t,p,radius,moves,line=[]):
 if sim.Vale.Isles.region(p)<0 or sim.Vale.Isles.bridge(p): return "Choose open land"
 var crowd=[]
 for b in sim.u.values():
  if b.hp<=0 or b.p.distance_to(p)>=radius+b.r+.4: continue
  if not sim.RTS.controls(b,t) or b.get("stun_until",0.)>sim.clock or b.get("taunt_until",0.)>sim.clock:
   return "Choose open ground"
  crowd.append(b)
 for b in crowd:
  if moves.has(b.id): continue
  var destination=aside(sim,b,p,radius,moves,line)
  if destination==null: return "No room for units to step aside"
  moves[b.id]=destination
 return ""

static func aside(sim,b,p,radius,moves,line):
 var angle=(b.p-p).angle()
 for i in 24:
  var turn=ceili(i*.5)*(1 if i%2 else -1)
  var q=p+Vector2.from_angle(angle+turn*TAU/24.)*(radius+b.r+.45)
  if q.distance_to(b.p)>radius+b.r+.5 or sim.clamp_map(q)!=q: continue
  if not sim.Fort.constrain(sim,b,q).is_equal_approx(q): continue
  if not sim.open_space(q,b.r,b.id): continue
  if line.any(func(center):return center.distance_to(q)<radius+b.r+.4): continue
  var free=true
  for id in moves:
   if moves[id].distance_to(q)<b.r+sim.u[id].r+.4:
    free=false
    break
  if free and clear_path(sim,b.p,q,b.r,b.id): return q
 return null

# Search the usual ring first. If a queue surrounds the building, fan
# recruits out beyond it without cancelling existing workers' orders.
static func muster(sim,origin,offset,radius,exclude):
 for ring in 4:
  var reach=origin.r+maxf(1.6,radius+.45)+ring*1.5
  var count=16+8*ring
  for i in count:
   var p=origin.p+Vector2.from_angle((i+offset)*TAU/count)*reach
   if sim.clamp_map(p)!=p or not sim.open_space(p,radius,exclude): continue
   if sim.Vale.Isles.region(origin.p)!=sim.Vale.Isles.region(p): continue
   var probe={p=origin.p,r=radius,k="soldier",t=origin.t,id=sim.serial}
   if not sim.Fort.constrain(sim,probe,p).is_equal_approx(p): continue
   if clear_path(sim,origin.p,p,radius,origin.id): return p
 return null

static func clear_path(sim,start,end,radius,skip):
 for b in sim.blockers_in(start,end,radius):
  if b.id==skip or not sim.solid(b): continue
  var closest=Geometry2D.get_closest_point_to_segment(b.p,start,end)
  if closest.distance_to(b.p)<radius+b.r: return false
 return true
