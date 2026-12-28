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
 "Shield allies inside a stationary 6 m circle for 5s."]
const RALLY_RADIUS=9.
const RADIUS=6.
const PRISM_COST=100
const RENEW_RANGE=15.
const RENEW_HEAL=35
const RENEW_DELAY=3.

static func setup(a):
 reset_kit(a)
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

static func in_support(sim,a,b,center,radius):
 return b.t==a.t and b.hp>0 and not sim.solid(b) and center.distance_squared_to(b.p)<=radius*radius

static func nearby_allies(sim,a):
 var count=0
 var radius=RALLY_RADIUS if a.lineage==Roster.Race.HUMAN else RADIUS
 for b in sim.u.values():
  if b.id!=a.id and in_support(sim,a,b,a.p,radius): count+=1
 return count

static func tick(sim,a):
 if sim.clock>=a.charge_until: a.charge=0
 if sim.clock>=a.barrier_until: a.barrier=0.
 if sim.clock>=a.haven_until: return
 for b in sim.u.values():
  if in_support(sim,a,b,a.haven,RADIUS):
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
    if not in_support(sim,a,b,a.p,RALLY_RADIUS): continue
    sim.helped(a,b)
    b.boost=maxf(b.boost,4.)
   sim.fx(a.p,a.p,Roster.COLORS[0],RALLY_RADIUS)
  Roster.Race.ELF:
   var direction=a.move.normalized()
   if direction==Vector2.ZERO: direction=a.p.direction_to(point)
   if direction==Vector2.ZERO: direction=Vector2(sin(a.face),cos(a.face))
   var start=a.p
   # Sweep in short steps to stop at map edges and solid terrain.
   for i in 28:
    var next=a.p+direction*.25
    if not sim.Vale.Isles.walkable(next) or sim.clamp_map(next)!=next or sim.Fort.constrain(sim,a,next)!=next: break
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

# The host owns equipment, recharge and vertical movement. Horizontal travel
# still uses the same collision sweep as every other hero.
const NAMES=["Arc carbine","Star rifle","Ember orb","Flash prism"]
const INFO=["Rapid arc bolts. Right click to focus.","Slow, long-range bolts. Right click to zoom.",
 "Left click to throw a delayed blast.","Left click to throw a blinding prism."]
const CAPACITY=[24,6]
const RELOAD_TIME=[1.,1.55]
const DRAW_TIME=.25
const AIR_TIME=.65
const WALK=1
const CROUCH=2

static func reset_kit(a):
 a.weapon=0
 a.previous=1
 a.ammo=CAPACITY.duplicate()
 a.loading=0.
 a.drawing=0.
 a.stance=0
 a.duck=0.
 a.lift=0.
 a.air=0.
 a.jump_lock=0.
 a.shot_at=-10.
 a.scope=false

static func equip(a,index):
 if index<0 or index>=NAMES.size() or a.weapon==index: return
 a.previous=a.weapon
 a.weapon=index
 a.scope=false
 a.loading=0.
 a.drawing=DRAW_TIME

static func reload_cell(a):
 if a.weapon>=2 or a.drawing>0 or a.loading>0 or a.ammo[a.weapon]>=CAPACITY[a.weapon]: return
 a.loading=RELOAD_TIME[a.weapon]
 a.scope=false

static func order(sim,a,action):
 if a.blind>0: return
 if action==Cmd.JUMP:
  if a.air>0 or a.jump_lock>0: return
  sim.interrupt(a)
  a.air=AIR_TIME
  a.jump_lock=AIR_TIME+.17
 elif action==Cmd.RELOAD:
  reload_cell(a)
 elif action==Cmd.LAST_WEAPON:
  equip(a,a.previous)
 elif action in [Cmd.NEXT_WEAPON,Cmd.PREV_WEAPON]:
  equip(a,posmod(a.weapon+(1 if action==Cmd.NEXT_WEAPON else -1),NAMES.size()))
 else:
  equip(a,action-Cmd.EQUIP)

static func step(a,dt,clock):
 a.drawing=maxf(0.,a.drawing-dt-.000001)
 if a.loading>0:
  a.loading=maxf(0.,a.loading-dt-.000001)
  if a.loading==0: a.ammo[a.weapon]=CAPACITY[a.weapon]
 a.air=maxf(0.,a.air-dt-.000001)
 a.jump_lock=maxf(0.,a.jump_lock-dt-.000001)
 var t=a.air/AIR_TIME
 a.lift=4.*1.04*t*(1.-t)
 if clock-a.stamp>.45: a.stance=0
 a.duck=move_toward(a.duck,1. if a.stance==CROUCH and a.air==0 else 0.,dt*6.)

static func eye(a):
 return 1.62+a.lift-.53*a.duck

static func pace(a):
 var walk=.56 if a.stance==WALK else 1.
 return minf(walk,1.-.61*a.duck)*(.72 if a.scope else 1.)

static func trigger(sim,a):
 if a.loading>0 or a.drawing>0 or a.wait>0: return
 if a.weapon<2:
  if a.ammo[a.weapon]<=0:
   reload_cell(a)
   return
  sim.shoot(a)
  return
 var utility=a.weapon-2
 if a.cd[utility]>0: return
 var dir=Vector2(a.aim.x,a.aim.z)
 var reach=clampf(eye(a)*dir.length()/maxf(.01,-a.aim.y),0.,18.)
 sim.cast(a,utility,sim.clamp_map(a.p+dir.normalized()*reach))
 if a.cd[utility]>0:
  equip(a,a.previous if a.previous<2 else 0)

static func binding(key):
 var slot=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8].find(key)
 if slot>=0: return Cmd.EQUIP+slot if slot<4 else Cmd.POWER+slot-4
 return {KEY_Q:Cmd.LAST_WEAPON,KEY_R:Cmd.RELOAD,KEY_SPACE:Cmd.JUMP,KEY_E:Cmd.ULTIMATE,
  KEY_B:Cmd.RECALL,KEY_G:Cmd.RESCUE}.get(key,-1)
