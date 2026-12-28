extends RefCounted
const Roster=preload("res://roster.gd")

const NAMES=Roster.RACES
const TITLES=["Vanguard","Sun Knight","Stonewarden","Reaver"]
const COLORS=Roster.COLORS
const SKILLS=[
 ["Cleave","Charge","Iron skin","Quake"],
 ["Siphon","Vault","War cry","Sunfall"],
 ["Crush","Tremor","Bulwark","Fault line"],
 ["Rend","Pounce","Frenzy","Ruin"]]
const TIMES=[[4,5,12,16],[4,5,12,16],[5,7,14,18],[4,6,13,17]]
const DETAILS=[
 ["Sweep nearby enemies for 72.","Rush 9 m and strike for 46.","Reduce damage by 68% for 3s.","After 0.8s deal 135 within 6 m."],
 ["Deal 52 and heal 36 on contact.","Rush 13 m and strike for 46.","Hasten allies 4s and shield for 2s.","Aim a 150 damage sunburst up to 18 m."],
 ["Deal 58 and slow foes 40% for 2s.","Rush 6 m and slow foes for 2s.","Shield allies within 6 m for 3s.","Aim a 120 damage shock that slows for 4s."],
 ["Deal 62, or 93 to foes below half HP.","Rush 10 m and gain haste for 2s.","Double attack speed and leech 15% for 2.5s.","Deal 130, or 210 to foes below half HP."]]
const BONUS=["+45 damage and 2 m reach","Heal nearby allies for 45","Slow for 4s and gain a 2s shield","Heal 25 per foe, up to 75"]
const RUSH=[9,13,6,10]
const MAX_STACKS=3
const WINDOW=6.
const GUARD_TIME=.5
const GUARD_HALF_ANGLE=PI/3.
const GUARD_LIMIT=100.
const GUARD_HINT="Aim F toward a hero. For 0.5s, the first hit in a 120° arc deals half damage (up to 100 blocked before shields) and grants one Momentum. A block refreshes Q."

const AURA_RADIUS=8.
const AURA_NAMES=["Vanguard's Call","Sunlight","Stone Veil + Sure Footing","Blood Hunt"]
const AURA_TEXT=[
 "Allies deal +6% damage to units above half HP inside the aura.",
 "Basic hits heal the weakest ally below half HP by 8 (troops 4).",
 "Allies take 8% less damage from beyond 8 m. Slows are halved.",
 "Allies deal 8% more damage to units below 25% HP."]
const AURA_UNITS=["shooter","wizard","soldier","archer","scout","cavalry","treant"]

# Derive membership at the instant of impact. No replicated buffs to expire
# when a unit moves, the Warrior dies or a bot hands over its seat.
static func covers(leader,unit) -> bool:
 return leader.hp>0 and unit.hp>0 and unit.t==leader.t and unit.k in AURA_UNITS and leader.p.distance_squared_to(unit.p)<=AURA_RADIUS*AURA_RADIUS

static func damage(sim,source,target,amount):
 if source.t<2 and source.k in AURA_UNITS and not sim.solid(target):
  var leader=sim.u[Roster.slot(source.t,Roster.WARRIOR)]
  if covers(leader,source):
   var bonus=1.
   if leader.lineage==Roster.Race.HUMAN and target.hp>target.cap*.5 and leader.p.distance_squared_to(target.p)<=AURA_RADIUS*AURA_RADIUS: bonus=1.06
   if leader.lineage==Roster.Race.ORC and target.hp<target.cap*.25: bonus=1.08
   if bonus>1.:
    amount*=bonus
    sim.helped(leader,source)
 if target.t<2 and source.p.distance_squared_to(target.p)>AURA_RADIUS*AURA_RADIUS:
  var defender=sim.u[Roster.slot(target.t,Roster.WARRIOR)]
  if defender.lineage==Roster.Race.DWARF and covers(defender,target):
   amount*=.92
   sim.helped(defender,target)
 return amount

static func slow_factor(sim,unit):
 if unit.t<2:
  var leader=sim.u[Roster.slot(unit.t,Roster.WARRIOR)]
  if leader.lineage==Roster.Race.DWARF and covers(leader,unit): return .8
 return .6

static func sunlight(sim,leader):
 var ally=null
 var lowest=1.
 for unit in sim.u.values():
  if unit.hp>=unit.cap*.5 or not covers(leader,unit): continue
  var fraction=unit.hp/unit.cap
  if fraction<lowest:
   ally=unit
   lowest=fraction
 if ally:
  ally.hp=minf(ally.cap,ally.hp+(8 if ally.id<Roster.SIZE else 4))
  sim.helped(leader,ally)
  sim.fx(leader.p,ally.p,Color("88ffb9"))

static func setup(a):
 a.merge({lineage=a.t,claimed=false})
 reset(a)

static func reset(a):
 a.momentum=0
 a.expires=0.
 a.frenzy=0.
 a.swing_until=0.
 a.empowered_until=0.
 a.guard_until=0.
 a.guard_dir=Vector2.ZERO
 a.counter_until=0.

static func claim(a,choice):
 if a.k!="warrior" or a.claimed or choice<0 or choice>=NAMES.size(): return false
 a.claimed=true
 a.lineage=choice
 reset(a)
 for i in 4: a.cd[i]=minf(a.cd[i],TIMES[choice][i])
 return true

static func hit(sim,a,b):
 a.swing_until=sim.clock+.27
 if b.k in sim.BASES or b.k=="wall": return
 gain_momentum(sim,a)

static func gain_momentum(sim,a):
 if a.expires<=sim.clock: a.momentum=0
 a.momentum=mini(MAX_STACKS,a.momentum+1)
 a.expires=sim.clock+WINDOW

# The arc stays where F was aimed, even if an automatic swing turns the model.
static func guard(sim,a,source,amount):
 if amount<=0 or a.guard_until<=sim.clock+.000001 or source.id>=Roster.SIZE: return amount
 if a.guard_dir.dot(a.p.direction_to(source.p))<cos(GUARD_HALF_ANGLE)-.00001: return amount
 a.guard_until=0.
 a.counter_until=sim.clock+.7
 a.cd[0]=0.
 gain_momentum(sim,a)
 sim.fx(a.p,a.p,Color("ffda81"),1.6)
 return amount-minf(GUARD_LIMIT,amount*.5)

static func can_contact(sim,a,b) -> bool:
 if b.k in ["dragon","whelp"] and a.p.distance_to(sim.Dragon.DEN)>sim.Dragon.RADIUS: return false
 return sim.Fort.permitted(sim,a,b)

# Pick the closest visible center under the pointer. A stable slot breaks ties.
static func pick(sim,a,p,units_only=false) -> int:
 var best=INF
 var id=-1
 for b in sim.u.values():
  if b.t==a.t or not sim.active(b): continue
  var d=b.p.distance_squared_to(p)
  if d>=(b.r+1.)*(b.r+1.) or d>best or (d==best and b.id>=id): continue
  if units_only and sim.solid(b): continue
  if not sim.Fort.permitted(sim,a,b) or not sim.seen(b.p,a.t): continue
  best=d
  id=b.id
 return id

static func rush(sim,a,q,rad):
 var start=a.p
 var race=a.lineage
 var manual=sim.humans.has(a.id)
 var lock=pick(sim,a,q,true) if manual else -1
 for step in RUSH[race]*2:
  if a.p.is_equal_approx(q): break
  sim.direct_step(a,q,.025,20)
 a.goal=a.p
 sim.navigation.routes.erase(a.id)
 if a.target>=0:
  var old=sim.u.get(a.target)
  if not old or start.distance_squared_to(old.p)<a.p.distance_squared_to(old.p): a.target=-1
 sim.fx(start,a.p,COLORS[race])
 pulse(sim,a,a.p,2.+rad,46*a.power,2. if race==Roster.Race.DWARF else 0.)
 if race==Roster.Race.ORC: a.boost=maxf(a.boost,2.)
 if lock>=0:
  var b=sim.u.get(lock)
  if b and b.hp>0 and a.p.distance_to(b.p)<=2.+rad+b.r and can_contact(sim,a,b) and not sim.blocked(a,b):
   a.target=lock

static func aid(sim,a,radius,shield,haste,heal):
 for b in sim.u.values():
  if b.t!=a.t or b.hp<=0 or sim.solid(b) or b.p.distance_to(a.p)>radius: continue
  if shield>0 or haste>0 or b.hp<b.cap: sim.helped(a,b)
  b.shield=maxf(b.shield,shield)
  b.boost=maxf(b.boost,haste)
  b.hp=minf(b.cap,b.hp+heal)
 sim.fx(a.p,a.p,COLORS[a.lineage],radius)

# Resolve control and missing-health bonuses against the units present on impact.
static func pulse(sim,a,p,radius,damage,slow=0.,bonus=0.):
 var units=0
 sim.fx(p,p,COLORS[a.lineage],radius)
 for b in sim.u.values():
  if b.t==a.t or not sim.active(b) or b.p.distance_to(p)>radius+b.r: continue
  var mobile=not sim.solid(b)
  if mobile:
   if not can_contact(sim,a,b): continue
   units+=1
   if slow>0: b.slow_until=maxf(b.get("slow_until",0.),sim.clock+slow)
  sim.hurt(a,b,damage+(bonus if mobile and b.hp<b.cap*.5 else 0.))
 return units

static func cast(sim,a,i,q,rad):
 var race=a.lineage
 var full=a.momentum==MAX_STACKS and a.expires>sim.clock
 match i:
  0:
   a.swing_until=sim.clock+.27
   var reach=4.+rad+(2. if full and race==Roster.Race.HUMAN else 0.)
   var damage=[72,52,58,62][race]+(45 if full and race==Roster.Race.HUMAN else 0)
   var slow=(4. if full else 2.) if race==Roster.Race.DWARF else 0.
   var hits=pulse(sim,a,a.p,reach,damage*a.power,slow,31*a.power if race==Roster.Race.ORC else 0.)
   if hits>0:
    if race==Roster.Race.ELF: a.hp=minf(a.cap,a.hp+36)
    if full:
     a.momentum=0
     a.empowered_until=sim.clock+.75
     match race:
      Roster.Race.ELF: aid(sim,a,7.,0.,0.,45)
      Roster.Race.DWARF: a.shield=maxf(a.shield,2.)
      Roster.Race.ORC: a.hp=minf(a.cap,a.hp+mini(75,25*hits))
  1: rush(sim,a,q,rad)
  2:
   a.guard_dir=a.p.direction_to(q) if q!=a.p else Vector2(sin(a.face),cos(a.face))
   a.guard_until=sim.clock+GUARD_TIME
   match race:
    Roster.Race.HUMAN: a.shield=maxf(a.shield,3.)
    Roster.Race.ELF: aid(sim,a,8.,2.,4.,0.)
    Roster.Race.DWARF: aid(sim,a,6.,3.,0.,0.)
    Roster.Race.ORC:
     a.shield=maxf(a.shield,.5)
     a.frenzy=sim.clock+2.5
     a.wait=minf(a.wait,.32)
   if race in [Roster.Race.HUMAN,Roster.Race.ORC]: sim.fx(a.p,a.p,COLORS[race],2.)
  3:
   var center=q if race in [Roster.Race.ELF,Roster.Race.DWARF] else a.p
   sim.windup(a,center,[6,4,6,5][race]+rad,[135,150,120,130][race],.8)
   var strike=sim.strikes.back()
   strike.slow=4. if race==Roster.Race.DWARF else 0.
   strike.bonus=80*a.power if race==Roster.Race.ORC else 0.
 a.cd[i]=TIMES[race][i]
