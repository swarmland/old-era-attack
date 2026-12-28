extends RefCounted
const Roster=preload("res://roster.gd")
const Fort=preload("res://stronghold.gd")

const NAMES=[Roster.RACES[0],Roster.RACES[1],Roster.RACES[2]]
const COLORS=Roster.COLORS
const SPECIALISTS=["Vanguard","Ranger","Breaker"]
const SPECIALTY=["soldier","archer","siege"]
const POWERS=["Muster","Bloom","Reforge"]
const ECONOMY=["Gold miners carry 9 gold instead of 6.","Woodcutters carry 9 wood instead of 6.","Quarries yield 9 stone instead of 6."]
const ARMY=["Vanguard infantry move 25% faster and hit 35% harder.","Rangers move 15% faster and fire from 2 m farther away.","Breakers and towers deal 30% more damage."]
const DECREE=["Call two Vanguard for 20s with a 1.5s shield.","Heal allies for 50 HP and speed them up for 3s.","Repair siege and buildings for 160 HP, palaces for 65."]
const GROUPS=["All","Line","Ranged","Riders"]
const RADIUS=10.
const WATER=15

static func create(t):
 var goal=Fort.point(1-t,88.)
 return {town=preload("res://population.gd").create(),fort=Fort.create(),race=t,locked=false,orders=[goal,goal,goal,goal],guard=[false,false,false,false]}

static func group(k):
 match k:
  "soldier","treant": return 1
  "archer","siege": return 2
  "scout","cavalry": return 3
 return 0

static func yield_for(race,site):
 return 9 if race==site else 6

static func specialist(a,race):
 return a.job!=-2 and a.k==SPECIALTY[race]

static func stats(a,race,base):
 if not specialist(a,race) and not (race==Roster.Race.DWARF and a.k=="tower"): return base
 var result=base.duplicate()
 match race:
  Roster.Race.HUMAN:
   result[1]*=1.25
   result[3]*=1.35
  Roster.Race.ELF:
   result[1]*=1.15
   result[2]+=2
  Roster.Race.DWARF:
   result[3]*=1.30
 return result

static func name_of(k,race):
 if k==SPECIALTY[race]: return SPECIALISTS[race]
 return "University" if k=="academy" else k.capitalize()

static func set_order(crown,index,point,defend):
 for j in 4:
  if index==0 or index==j:
   crown.orders[j]=point
   crown.guard[j]=defend

static func decree_targets(sim,a,p):
 var allies=[]
 for b in sim.u.values():
  if b.hp>0 and b.t==a.t and b.k!="wall" and b.p.distance_squared_to(p)<=RADIUS*RADIUS:
   allies.append(b)
 return allies

static func decree(sim,a,p):
 var race=sim.crowns[a.t].race
 var allies=decree_targets(sim,a,p)
 if allies.is_empty():
  sim.note(a,"Aim within 10 m of allies")
  return false
 if sim.banks[a.t][3]<WATER:
  sim.note(a,"Need 15 water")
  return false
 var spawns=[]
 if race==Roster.Race.HUMAN:
  # Reinforcements arrive at a friendly position, never through a wall at the cursor.
  var anchor=allies[0]
  for b in allies:
   if b.p.distance_to(p)<anchor.p.distance_to(p): anchor=b
  for j in 32:
   var spot=anchor.p+Vector2.from_angle(j*2.4)*(anchor.r+1.+floorf(j/8.))
   if spot!=sim.clamp_map(spot): continue
   if spawns.size()>0 and spot.distance_to(spawns[0])<1.1: continue
   if sim.open_space(spot,.45):
    spawns.append(spot)
    if spawns.size()==2: break
  if spawns.size()<2:
   sim.note(a,"No room for reinforcements")
   return false
 sim.banks[a.t][3]-=WATER
 for b in allies:
  sim.helped(a,b)
  b.shield=maxf(b.shield,4.)
  if race==Roster.Race.ELF and b.k not in sim.BASES and b.k!="siege":
   b.hp=minf(b.cap,b.hp+50)
   b.boost=maxf(b.boost,3.)
  elif race==Roster.Race.DWARF and (b.k in sim.BASES or b.k=="siege"):
   b.hp=minf(b.cap,b.hp+(65 if b.k=="palace" else 160))
 for spot in spawns:
  var reinforcement=sim.spawn("soldier",a.t,spot)
  reinforcement.life=20.
  reinforcement.shield=1.5
 sim.fx(p,p,COLORS[race],RADIUS)
 sim.note(a,POWERS[race]+"   ·   Allies protected for 4s")
 return true
