extends RefCounted
const Cmd=preload("res://commands.gd")
const Roster=preload("res://roster.gd")
const TITLES=["Sunwatch","Windrunner","Runekeeper"]
const TRAITS=["Sunmark","Renewal","Stoneguard"]
const POWERS=["Rally","Slipstep","Haven"]
const COOLDOWNS=[13.,8.,16.]
const PASSIVE_TEXT=[
 "Mark the target for 4s. Your team deals 12% more damage.",
 "Gain haste and 25 HP. Heal one ally within 15 m for 35 HP every 3s.",
 "Gain a 30 HP barrier for 5s. It refreshes without stacking."]
const ACTIVE_TEXT=[
 "Hasten yourself and allies within 9 m for 4s.",
 "Dash up to 7 m in your movement direction, or forward.",
 "Create a 5s circle that shields allies who stand inside."]
const RADIUS=6.
const PRISM_COST=100
const RENEW_RANGE=15.
const RENEW_HEAL=35
const RENEW_DELAY=3.

static func setup(a):
 a.merge({lineage=a.t,claimed=false,renew_at=0.,charge=0,charge_until=0.,proc_until=0.,
  barrier=0.,barrier_until=0.,haven=Vector2.ZERO,haven_until=0.,
  hit_seq=0,hit_until=0.,hit_damage=0,critical=false,finish=false})

static func clear_streak(a):
 a.charge=0
 a.charge_until=0.
 a.proc_until=0.
 a.barrier=0.
 a.hit_until=0.

static func claim(a,choice):
 if a.k!="shooter" or a.claimed or choice<0 or choice>=TITLES.size(): return false
 a.claimed=true
 a.lineage=choice
 a.cd[3]=minf(a.cd[3],COOLDOWNS[choice])
 clear_streak(a)
 a.haven_until=0.
 return true

static func threshold(a):
 return 2 if "Prism" in a.items else 3

static func buy_prism(sim,a):
 if "Prism" in a.items: return sim.note(a,"Prism already equipped")
 if a.gold<PRISM_COST or a.items.size()>=Cmd.ITEM_LIMIT:
  return sim.note(a,"Need 100 gold and an open slot")
 Cmd.equip(a,"Prism")
 a.gold-=PRISM_COST
 a.charge=mini(a.charge,threshold(a)-1)
 sim.note(a,"Prism equipped   ·   Two hits to charge")

static func tick(sim,a):
 if sim.clock>=a.charge_until: a.charge=0
 if sim.clock>=a.barrier_until: a.barrier=0.
 if sim.clock>=a.haven_until: return
 for b in sim.u.values():
  if b.t!=a.t or b.hp<=0 or sim.solid(b): continue
  if a.haven.distance_squared_to(b.p)<=RADIUS*RADIUS:
   b.shield=maxf(b.shield,.15)
   sim.helped(a,b)

static func impact(sim,a,b,before,critical):
 a.hit_seq+=1
 a.hit_until=sim.clock+.42
 a.hit_damage=roundi(before-b.hp)
 a.critical=critical
 a.finish=b.hp<=0
 if sim.solid(b) or b.k in sim.BASES or b.k=="wall": return
 a.charge+=1
 a.charge_until=sim.clock+4.
 if a.charge<threshold(a): return
 a.charge=0
 a.proc_until=sim.clock+.65
 var point=a.p
 match a.lineage:
  Roster.Race.HUMAN:
   if b.hp<=0:
    # Carry the last pip into the next encounter if there is nothing left to mark.
    a.charge=threshold(a)-1
    a.proc_until=0.
    return
   b.mark_team=a.t
   b.mark_end=sim.clock+4.
   point=b.p
  Roster.Race.ELF:
   a.hp=minf(a.cap,a.hp+25)
   a.boost=maxf(a.boost,.85)
   if sim.clock>=a.renew_at:
    var ally=null
    var lowest=1.
    for id in Roster.members(a.t):
     var friend=sim.u[id]
     if id==a.id or friend.hp<=0 or friend.p.distance_to(a.p)>RENEW_RANGE: continue
     if friend.hp/friend.cap<lowest:
      lowest=friend.hp/friend.cap
      ally=friend
    if ally:
     ally.hp=minf(ally.cap,ally.hp+RENEW_HEAL)
     sim.helped(a,ally)
     sim.fx(ally.p,ally.p,Roster.COLORS[1],1.4)
     a.renew_at=sim.clock+RENEW_DELAY
  Roster.Race.DWARF:
   a.barrier=30.
   a.barrier_until=sim.clock+5.
 sim.fx(point,point,Roster.COLORS[a.lineage],1.7)

static func activate(sim,a,point):
 match a.lineage:
  Roster.Race.HUMAN:
   for b in sim.u.values():
    if b.t!=a.t or b.hp<=0 or sim.solid(b) or a.p.distance_to(b.p)>9: continue
    sim.helped(a,b)
    b.boost=maxf(b.boost,4.)
   sim.fx(a.p,a.p,Roster.COLORS[0],9)
  Roster.Race.ELF:
   var direction=a.move.normalized()
   if direction==Vector2.ZERO: direction=a.p.direction_to(point)
   if direction==Vector2.ZERO: direction=Vector2(sin(a.face),cos(a.face))
   var start=a.p
   # Sweep in short steps to stop at map edges and solid terrain.
   for i in 28:
    var next=a.p+direction*.25
    if sim.clamp_map(next)!=next or sim.Fort.constrain(sim,a,next)!=next: break
    var blocked=false
    for b in sim.u.values():
     if sim.solid(b) and b.p.distance_to(next)<b.r+a.r:
      blocked=true
      break
    if blocked: break
    a.p=next
   if start==a.p:
    sim.note(a,"Path blocked")
    return false
   sim.fx(start,a.p,Roster.COLORS[1])
   sim.fx(a.p,a.p,Roster.COLORS[1],1.5)
  Roster.Race.DWARF:
   a.haven=a.p
   a.haven_until=sim.clock+5.
   tick(sim,a)
   sim.fx(a.p,a.p,Roster.COLORS[2],RADIUS)
 a.scope=false
 a.cd[3]=COOLDOWNS[a.lineage]
 return true
