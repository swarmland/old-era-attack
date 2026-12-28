extends RefCounted
const Progress=preload("res://progression.gd")
const Roster=preload("res://roster.gd")
const Cmd=preload("res://commands.gd")
const CAST=[20.,.65,.8,1.75]
const TIMES=[26,5,65,65]
const RANGE=11.
const HEIGHT=5.5
const ORB_LIMIT=600.
const ORB_RADIUS=6.
const HELP=[
 "Drain 32 HP/s for up to 20s. Allies and enemies are hit. Q again restores up to 600 HP and 60 mana to each ally near the cursor.",
 "Deal 110 fire damage within 5 m after 0.65s.",
 "For 30s prevent 40% of incoming damage and reflect it to the attacker. Reflected hits cannot bounce.",
 "Raise an 11 m mountain for 30s. Siege slows 60%. R again collapses it. Fall damage hits both sides."]

static func human(a):
 return a.lineage==Roster.Race.HUMAN

static func drain_radius(s):
 return 2.5+s.rad+s.ticks*.25

static func eligible(sim,b):
 return sim.active(b) and not sim.solid(b) and b.k not in ["vine","warship","transport","king","whelp"]

static func orb_ready(a,clock):
 return a.get("orb_end",0.)>clock and a.get("orb",0.)>0

static func discharge(sim,a,p):
 var q=sim.Wizard.aim(sim,a,p)
 var amount=a.orb
 a.erase("orb")
 a.erase("orb_end")
 sim.fx(a.p,q,Color("9feaff"))
 sim.fx(q,q,Color.AQUAMARINE,ORB_RADIUS)
 for b in sim.u.values():
  if b.t!=a.t or not eligible(sim,b) or b.p.distance_squared_to(q)>ORB_RADIUS*ORB_RADIUS: continue
  if b.hp<b.cap or (b.k=="wizard" and b.mana<100): sim.helped(a,b)
  b.hp=minf(b.cap,b.hp+amount)
  if b.k=="wizard": b.mana=minf(100.,b.mana+amount*.1)
 return true

static func channel(sim,a,s):
 while s.ticks<40 and sim.clock+.00001>=s.ends-CAST[0]+(s.ticks+1)*.5:
  if not s.ticks:
   a.mana-=sim.Wizard.COST
   a.cd[0]=Progress.cooldown(a,0,TIMES[0])
  s.ticks+=1
  var radius=drain_radius(s)
  var targets=0
  for b in sim.u.values():
   if not eligible(sim,b) or b.p.distance_squared_to(s.q)>radius*radius: continue
   var before=b.hp
   sim.hurt(a,b,16.*a.power,true)
   if a.hp<=0 or not a.spell: return
   if before>b.hp:
    s.charge=minf(ORB_LIMIT,s.charge+before-b.hp)
    if b.t!=a.t: targets+=1
  sim.fx(s.q,s.q,Color("a565ff"),radius)
  if not sim.humans.has(a.id) and (s.ticks>=10 or targets==0 or a.hp<a.cap*.25):
   var ally=a
   for id in Roster.heroes(a.t):
    var b=sim.u[id]
    if b.hp>0 and b.p.distance_to(a.p)<=18. and b.hp/b.cap<ally.hp/ally.cap: ally=b
   sim.Wizard.cancel(sim,a)
   if orb_ready(a,sim.clock): discharge(sim,a,ally.p)
   return
 if sim.clock+.00001>=s.ends: sim.Wizard.cancel(sim,a)

static func reissue(sim,a,action,p):
 if action==Cmd.ULTIMATE and sim.crowns[a.t].has("summit"):
  collapse(sim,a)
  return true
 if action==Cmd.PRIMARY and a.spell.has("charge"):
  sim.Wizard.cancel(sim,a)
  if orb_ready(a,sim.clock): discharge(sim,a,p)
  return true
 if action==Cmd.PRIMARY and not a.spell and orb_ready(a,sim.clock):
  sim.interrupt(a)
  return discharge(sim,a,p)
 return false

static func release(sim,a,s):
 match s.slot:
  Cmd.THIRD:
   a.arcane_end=sim.clock+30.
   sim.fx(a.p,a.p,Color("6ccfff"),2.)
  Cmd.ULTIMATE:
   if not valid_peak(sim,s.q): return sim.note(a,"Choose clear land away from other peaks")
   sim.crowns[a.t].summit={p=s.q,ends=sim.clock+30.}
   sim.fx(s.q,s.q,Color("e2a058"),RANGE)
 return true

static func valid_peak(sim,p):
 if not sim.Vale.Isles.walkable(p): return false
 for crown in sim.crowns:
  if crown.has("summit") and crown.summit.p.distance_to(p)<RANGE*2.: return false
 return true

# Camera, terrain queries and character poses use the same elevation
# as the vertex displacement in summit_profile.gdshaderinc.
static func surface_height(d:Vector2) -> float:
 var s=1.-d.length_squared()/(RANGE*RANGE)
 if s<=0.: return 0.
 var ridge=.87*d.x+.493*d.y
 var crosscut=-.493*d.x+.87*d.y
 var strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut)
 var joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5
 var spine=1.-smoothstep(.4,7.4,absf(crosscut+.33*strata))
 var rock=3.35*joint+2.17*(spine-.48)+.43*strata
 # Recess the softer beds within the outer skirt. Preserve both
 # the summit cap and the radial limit used by the collapse spell.
 var r=d.length()/RANGE
 var notch=.5+.24*sin(1.14*ridge+.27*crosscut)+.26*sin(.97*crosscut+.24*ridge)
 var wear=.067*smoothstep(.44,.94,r)*notch*notch*notch*clampf(.65-.42*rock,0.,1.)
 var q=minf(1.,r+wear)
 var fall=(q-.15)/.82
 if q<.30: fall=q*q/.492
 elif q>.94: fall=1.-(1.-q)*(1.-q)/.0984
 return clampf(HEIGHT*(1.-fall)+1.476*r*r*(1.-fall)*rock,.8*s*s,HEIGHT)

# Collapse damage stays radial regardless of the individual rock ledges.
static func profile(distance_squared):
 if distance_squared>=RANGE*RANGE: return 0.
 var slope=1.-distance_squared/(RANGE*RANGE)
 return HEIGHT*slope*slope

static func elevation(crowns,p):
 for crown in crowns:
  if crown.has("summit"):
   var h=surface_height(p-crown.summit.p)
   if h>0: return h
 return 0.

static func collapse(sim,a):
 var crown=sim.crowns[a.t]
 var p=crown.summit.p
 crown.erase("summit")
 sim.fx(p,p,Color("ffb76c"),RANGE)
 for b in sim.u.values():
  if b.k=="siege" or not eligible(sim,b): continue
  var fall=profile(b.p.distance_squared_to(p))
  if fall>0: sim.hurt(a,b,fall*60.,true)

static func update(sim,a):
 var peak=sim.crowns[a.t].get("summit")
 if peak and sim.clock+.00001>=peak.ends: collapse(sim,a)
 if a.get("orb_end",INF)<=sim.clock:
  a.erase("orb")
  a.erase("orb_end")

static func bot(sim,a,b,gap):
 if a.spell or a.mana<20: return
 var peak=sim.crowns[a.t].get("summit")
 if peak and peak.ends-sim.clock<28 and b.p.distance_to(peak.p)<6. and a.p.distance_to(peak.p)>8.:
  sim.command(a.id,3,b.p)
 elif Progress.ready(a,2) and b.id<Roster.SIZE:
  sim.command(a.id,2,a.p)
 elif Progress.ready(a,1): sim.command(a.id,1,b.p)
 elif gap>8. and gap<17. and Progress.ready(a,3) and b.id<Roster.SIZE:
  sim.command(a.id,3,b.p)
 elif gap>5. and gap<17. and Progress.ready(a,0) and eligible(sim,b):
  for id in Roster.heroes(a.t):
   if sim.u[id].p.distance_to(b.p)<5.: return
  sim.command(a.id,0,b.p)

# Evaluate only while a mountain exists. The same profile places models and
# resolves contact between the ground and a ranged attack.
static func ground_hit(crowns,start,ray,limit):
 if not crowns[0].has("summit") and not crowns[1].has("summit"): return limit
 for i in range(1,ceili(limit*3.)):
  var sample=start+ray*(i/3.)
  var h=elevation(crowns,Vector2(sample.x,sample.z))
  if h>0 and sample.y<h: return i/3.
 return limit
