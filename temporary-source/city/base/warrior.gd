extends RefCounted
const Roster=preload("res://.tmp/city/base/roster.gd")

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
 ["Deal 62, or 93 to foes below half HP.","Rush 10 m and gain haste for 2s.","Double attack speed and leech 25% for 4s.","Deal 130, or 210 to foes below half HP."]]
const BONUS=["+45 damage and 2 m reach","Heal nearby allies for 45","Slow for 4s and gain a 2s shield","Heal 25 per foe, up to 75"]
const RUSH=[9,13,6,10]
const MAX_STACKS=3
const WINDOW=6.

static func setup(a):
 a.merge({lineage=a.t,claimed=false,swing_until=0.,momentum=0,expires=0.,frenzy=0.,empowered_until=0.})

static func reset(a):
 a.momentum=0
 a.expires=0.
 a.frenzy=0.
 a.swing_until=0.
 a.empowered_until=0.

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
 a.momentum=mini(MAX_STACKS,a.momentum+1)
 a.expires=sim.clock+WINDOW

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
  1:
   var start=a.p
   for step in RUSH[race]*2: sim.walk(a,q,.025,20)
   a.goal=a.p
   if a.target>=0 and sim.u.has(a.target) and start.distance_to(sim.u[a.target].p)<a.p.distance_to(sim.u[a.target].p):
    a.target=-1
   sim.fx(start,a.p,COLORS[race])
   pulse(sim,a,a.p,2.+rad,46*a.power,2. if race==Roster.Race.DWARF else 0.)
   if race==Roster.Race.ORC: a.boost=maxf(a.boost,2.)
  2:
   match race:
    Roster.Race.HUMAN: a.shield=maxf(a.shield,3.)
    Roster.Race.ELF: aid(sim,a,8.,2.,4.,0.)
    Roster.Race.DWARF: aid(sim,a,6.,3.,0.,0.)
    Roster.Race.ORC:
     a.shield=maxf(a.shield,1.)
     a.frenzy=sim.clock+4.
     a.wait=minf(a.wait,.32)
   if race in [Roster.Race.HUMAN,Roster.Race.ORC]: sim.fx(a.p,a.p,COLORS[race],2.)
  3:
   var center=q if race in [Roster.Race.ELF,Roster.Race.DWARF] else a.p
   sim.windup(a,center,[6,4,6,5][race]+rad,[135,150,120,130][race],.8)
   var strike=sim.strikes.back()
   strike.slow=4. if race==Roster.Race.DWARF else 0.
   strike.bonus=80*a.power if race==Roster.Race.ORC else 0.
 a.cd[i]=TIMES[race][i]
