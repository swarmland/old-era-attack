extends RefCounted
const Cmd=preload("res://commands.gd")
const Roster=preload("res://roster.gd")
const TITLES=["Sunwatch","Windrunner","Runekeeper"]
const TRAITS=["Sunmark","Renewal","Stoneguard"]
const POWERS=["Rally","Slipstep","Haven"]
const COOLDOWNS=[13.,8.,16.]
const STONEGUARD=16.
const PRISM_GUARD=18.
const PASSIVE_TEXT=[
 "4s mark. Team deals +12%. Target deals 20% less to you.",
 "Gain haste and 25 HP. Heal one ally within 15 m for 35 HP every 3s.",
 "Refresh a %d HP barrier for 5s. %d HP with Prism."%[int(STONEGUARD),int(PRISM_GUARD)]]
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
 Gear.setup(a)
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

static func barrier_cap(a):
 return PRISM_GUARD if "Prism" in a.items else STONEGUARD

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
   a.barrier=barrier_cap(a)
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
const Gear=preload("res://arsenal.gd")
const NAMES=Gear.NAMES
const INFO=Gear.INFO
const CAPACITY=Gear.CAPACITY
const RELOAD_TIME=Gear.RELOAD
const DRAW_TIME=.21
const AIR_TIME=.65
const RUN=1
const CROUCH=2

static func default_gun(a):
 return Gear.CARBINE if Gear.owned(a,Gear.CARBINE) and Gear.stock(a,Gear.CARBINE)>0 else Gear.PISTOL

static func reset_kit(a):
 a.weapon=default_gun(a)
 a.previous=Gear.PISTOL
 a.loading=0.
 a.drawing=0.
 a.stance=0
 a.duck=0.
 a.prone=false
 a.crawl=0.
 a.lift=0.
 a.air=0.
 a.jump_lock=0.
 a.shot_at=-10.
 a.throw_at=-10.
 a.buffer_until=-1.
 a.release_fire=false
 a.scope=false

static func equip(a,index):
 if not Gear.selectable(a,index) or a.weapon==index: return
 # Keep quick switch useful when the last throwable leaves the hand.
 a.previous=a.weapon if Gear.selectable(a,a.weapon) else (Gear.PISTOL if index==Gear.CARBINE else default_gun(a))
 a.weapon=index
 a.scope=false
 a.loading=0.
 a.buffer_until=-1.
 a.drawing=DRAW_TIME

static func reload_cell(a):
 var i=a.weapon
 if i in Gear.BOMBS or a.drawing>0 or a.loading>0 or a.ammo[i]>=CAPACITY[i] or a.reserve[i]<=0: return
 a.loading=RELOAD_TIME[i]
 a.scope=false

static func order(sim,a,action):
 if action>=Cmd.BUY_GUN and action<=Cmd.SWIFT_ARMOR: return Gear.purchase(sim,a,action)
 if a.blind>0: return
 if action==Cmd.PRONE:
  if a.air<=0: a.prone=not a.prone
 elif action==Cmd.JUMP:
  if a.prone:
   a.prone=false
   return
  if a.air>0 or a.jump_lock>0: return
  sim.interrupt(a)
  a.air=AIR_TIME
  a.jump_lock=AIR_TIME+.17
 elif action==Cmd.RELOAD:
  reload_cell(a)
 elif action==Cmd.LAST_WEAPON:
  equip(a,a.previous)
 elif action in [Cmd.NEXT_WEAPON,Cmd.PREV_WEAPON]:
  for offset in range(1,NAMES.size()+1):
   var i=posmod(a.weapon+(offset if action==Cmd.NEXT_WEAPON else -offset),NAMES.size())
   if Gear.selectable(a,i):
    equip(a,i)
    break
 elif action>=Cmd.SELECT: equip(a,action-Cmd.SELECT)
 else: equip(a,action-Cmd.EQUIP)

static func step(a,dt,clock):
 a.drawing=maxf(0.,a.drawing-dt-.000001)
 if a.loading>0:
  a.loading=maxf(0.,a.loading-dt-.000001)
  if a.loading==0:
   var i=a.weapon
   var count=mini(a.reserve[i],CAPACITY[i]-a.ammo[i])
   a.reserve[i]-=count
   a.ammo[i]+=count
 a.air=maxf(0.,a.air-dt-.000001)
 a.jump_lock=maxf(0.,a.jump_lock-dt-.000001)
 var t=a.air/AIR_TIME
 a.lift=4.*1.04*t*(1.-t)
 if clock-a.stamp>.45: a.stance=0
 a.crawl=move_toward(a.crawl,float(a.prone),dt*4.)
 a.duck=move_toward(a.duck,1. if not a.prone and a.stance==CROUCH and a.air==0 else 0.,dt*6.)

static func eye(a):
 return Gear.eye(a)

static func pace(a):
 var run=1.42 if a.stance==RUN and not a.scope and not a.prone else 1.
 return run*(1.-.61*a.duck)*(1.-.78*a.crawl)*(.72 if a.scope else 1.)*Gear.SPEED[a.weapon]*(1.+.06*a.boots)

static func throw_orb(sim,a,short_throw):
 if Gear.toss(sim,a,short_throw):
  a.release_fire=not short_throw
  equip(a,a.previous if not a.previous in Gear.BOMBS and Gear.owned(a,a.previous) else default_gun(a))

static func trigger(sim,a):
 if a.loading>0: return
 if a.drawing>0:
  a.buffer_until=sim.clock+a.drawing+.06
  return
 if a.wait>0: return
 a.buffer_until=-1.
 if a.weapon in Gear.BOMBS: return throw_orb(sim,a,false)
 if a.ammo[a.weapon]<=0:
  reload_cell(a)
  return
 sim.shoot(a)

static func binding(key):
 var slot=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9].find(key)
 if slot>=0: return Cmd.EQUIP+slot if slot<4 else Cmd.SELECT+slot
 return {KEY_Q:Cmd.LAST_WEAPON,KEY_R:Cmd.RELOAD,KEY_SPACE:Cmd.JUMP,KEY_E:Cmd.ULTIMATE,
  KEY_B:Cmd.RECALL,KEY_G:Cmd.RESCUE,KEY_Z:Cmd.PRONE}.get(key,-1)

static func bot_supply(sim,a):
 if Gear.home(a) and Gear.stock(a,4)==0: Gear.purchase(sim,a,Cmd.SUPPLY+4)
 if Gear.home(a) and not a.claimed:
  for i in [0,2,1]:
   if Gear.owned(a,i) and Gear.stock(a,i)<=CAPACITY[i]: Gear.purchase(sim,a,Cmd.SUPPLY+i)
 if not ensure_stock(a) and not Gear.home(a) and a.recall<=0 and a.return_cd<=0: sim.recall(a)

# The duel arena shares equipment decisions but has no base or supply route.
static func ensure_stock(a):
 if Gear.stock(a,a.weapon)>0: return true
 for i in [0,1,4,7,8,5]:
  if Gear.owned(a,i) and Gear.stock(a,i)>0:
   equip(a,i)
   return true
 return false
