extends RefCounted
const Progress=preload("res://sim/progression.gd")
const Roster=preload("res://sim/roster.gd")
const NAMES=Roster.RACES
const COLORS=Roster.COLORS
const TITLES=["Vanguard","Shade","Shade","Vanguard"]
const FRONT=["Battle Cry","Stomp","Shield","Axe Dance"]
const SHADE=["Swift of Grace","Knife Motion","Poof","Dark Side"]
const SKILLS=[FRONT,SHADE,SHADE,FRONT]
const CRY_RANGE=[6.,7.,8.,9.]
const CRY_TIME=[2.,2.5,3.,3.5]
const CRY_CD=[18,17,16,15]
const PROTECTION=[.10,.15,.25,.35]
const FRONT_CD=[18,14,18,42]
const SHADE_CD=[16,10,9,60]
const TIMES=[FRONT_CD,SHADE_CD,SHADE_CD,FRONT_CD]
const SHORT_FRONT=["Draw foes into melee for 2–3.5s within 6–9 m.","Stun for 1.5s within 5 m. Deal 55 damage.",
 "Block shots and resist 65% frontal damage for 4s.","Spin for 4s. Eight hits ramp up to 420 total."]
const SHORT_SHADE=["Move and attack 55% faster for 4s.","Hold E to draw a 20 m slash. Release to deal 100.",
 "Blink up to 8 m toward the cursor.","5s invulnerability. Echo up to 450 damage ahead."]
const FRONT_HELP=[
 "Force nearby foes to close and fight in melee. Range and duration grow with rank.",
 "Stun enemies within 5 m for 1.5s and deal 55 damage.",
 "Face the cursor for a 4s barrier. Stop incoming shots and reduce frontal damage by 65%.",
 "Spin for 4s at 30% movement speed. Eight escalating hits deal 420 total within 5 m. Control interrupts."]
const SHADE_HELP=[
 "Gain 55% movement and attack speed for 4s.",
 "Hold E and trace up to 20 m from your feet. Release to slash for 100 per foe, once each. Tap for a straight cut.",
 "Blink up to 8 m toward the cursor. Walls and water stop you.",
 "Invulnerable for 5s. Echo actual unit damage (max 450) in a 9 m forward cone when it ends. Face your targets."]
const DETAILS=[FRONT_HELP,SHADE_HELP,SHADE_HELP,FRONT_HELP]
const GUARD_TIME=4.
const GUARD_HALF_ANGLE=PI/3.
const WIDTH=1.65
const AURA_RADIUS=8.
const DEFENSE="Nearby allies resist 10/15/25/35% plus 8 per hit, capped at 55% total."
const GRACE="Nearby allies move 8% faster."
const AURA_NAMES=["Shield Wall","Light Step","Light Step","Shield Wall"]
const AURA_TEXT=[DEFENSE,GRACE,GRACE,DEFENSE]
const MAX_PATH=20.
const SAMPLES=32
const DANCE=4.
const SHADOW=5.
const SWIFT=1.55
const ECHO_LIMIT=450.

static func front(a):
 return a.lineage in [Roster.Race.HUMAN,Roster.Race.ORC]

static func rank(a):
 return clampi((a.level-1)/3,0,3)

static func cry_index(a):
 return maxi(0,Progress.rank(a,0)-1)

static func cooldown(a,i):
 return Progress.cooldown(a,i,CRY_CD[cry_index(a)] if i==0 and front(a) else TIMES[a.lineage][i])

static func covers(leader,unit) -> bool:
 return leader.hp>0 and unit.hp>0 and unit.t==leader.t and unit.id!=leader.id and unit.k in [
  "shooter","wizard","soldier","archer","scout","cavalry","treant","villager","siege"] and leader.p.distance_squared_to(unit.p)<=AURA_RADIUS*AURA_RADIUS

static func damage(sim,_source,target,amount):
 if target.t<2:
  var defender=sim.u[Roster.slot(target.t,Roster.WARRIOR)]
  if front(defender) and covers(defender,target):
   sim.helped(defender,target)
   return maxf(amount*.45,amount*(1.-PROTECTION[rank(defender)])-8.)
 return amount

static func setup(a):
 a.merge({lineage=a.t,claimed=false})
 reset(a)

static func clear_kit(a):
 a.swift_until=0.
 a.swing_until=0.
 a.guard_until=0.
 a.guard_dir=Vector2.ZERO
 a.counter_until=0.
 a.dance_until=0.
 a.beats=0
 a.shadow_until=0.
 a.echo=0.

static func reset(a):
 clear_kit(a)
 a.erase("taunter")
 a.erase("taunt_until")
 a.erase("stun_until")

static func claim(a,choice):
 if a.k!="warrior" or a.claimed or choice<0 or choice>=NAMES.size(): return false
 a.claimed=true
 a.lineage=choice
 # A new controller inherits any enemy crowd control still in effect.
 clear_kit(a)
 for i in 4: a.cd[i]=minf(a.cd[i],TIMES[choice][i])
 return true


static func guard(sim,a,source,amount):
 if a.guard_until<=sim.clock or a.guard_dir.dot(a.p.direction_to(source.p))<cos(GUARD_HALF_ANGLE)-.00001: return amount
 a.counter_until=sim.clock+.25
 return amount*.35

# Intersect the actual shot with a finite upright plane before choosing a body.
static func barrier(sim,shooter,start,dist):
 var a=sim.u[Roster.slot(1-shooter.t,Roster.WARRIOR)]
 if a.hp<=0 or a.guard_until<=sim.clock: return dist
 var ray=Vector2(shooter.aim.x,shooter.aim.z)
 var forward=ray.dot(a.guard_dir)
 if forward>=-.0001: return dist
 var center=a.p+a.guard_dir*.85
 var t=(center-shooter.p).dot(a.guard_dir)/forward
 if t<0 or t>=dist or absf(start.y+shooter.aim.y*t-sim.Arcana.elevation(sim.crowns,a.p)-1.45)>1.45: return dist
 if (shooter.p+ray*t).distance_to(center)>WIDTH: return dist
 return t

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
  if not sim.Fort.permitted(sim,a,b) or not sim.visible_to(b,a.t): continue
  best=d
  id=b.id
 return id

static func enemy(sim,a,b):
 return a.t!=b.t and sim.active(b) and not sim.solid(b) and can_contact(sim,a,b)

static func control(sim,a,b,taunt):
 if b.k in ["dragon","king","warship","transport","vine"] or b.get("shadow_until",0.)>sim.clock: return
 if b.id<Roster.SIZE: sim.interrupt(b)
 if b.k=="wizard": sim.Wizard.cancel(sim,b)
 if b.k=="warrior":
  b.dance_until=0.
  b.guard_until=0.
 if b.has("camp"): sim.Guardians.cancel(sim,b)
 if taunt:
  b.taunter=a.id
  b.taunt_until=sim.clock+CRY_TIME[cry_index(a)]
 else: b.stun_until=sim.clock+1.5

static func forced(sim,a):
 return a.get("taunt_until",0.)>sim.clock and sim.u[a.taunter].hp>0

static func locked(sim,a):
 return a.get("stun_until",0.)>sim.clock or forced(sim,a)

static func obey(sim,a,stats,speed,dt):
 var leader=sim.u[a.taunter]
 var dir=leader.p-a.p
 if dir.length()>2.6+leader.r or sim.blocked(a,leader):
  sim.walk(a,leader.p,dt,speed)
 elif a.wait<=0:
  a.face=atan2(dir.x,dir.y)
  a.wait=maxf(.65,stats[4])
  sim.hurt(a,leader,minf(33,stats[3])*a.get("power",1.))
  sim.fx(a.p,leader.p,Color("ff9858"))

static func area(sim,a,radius,amount,cc=-1):
 sim.fx(a.p,a.p,COLORS[a.lineage],radius)
 for b in sim.u.values():
  if b.p.distance_squared_to(a.p)>(radius+b.r)*(radius+b.r) or not enemy(sim,a,b): continue
  if cc>=0: control(sim,a,b,cc==0)
  if amount>0: sim.hurt(a,b,amount*a.power)

static func trace_path(start,points):
 var path=PackedVector2Array([start])
 var remaining=MAX_PATH
 for point in points:
  var prev=path[-1]
  var step=(point-prev).limit_length(remaining)
  if step.length()<.01: continue
  path.append(prev+step)
  remaining-=step.length()
  if remaining<.01: break
 return path

static func slash(sim,a,points,rad):
 var path=trace_path(a.p,points)
 var struck={}
 for j in range(1,path.size()):
  sim.fx(path[j-1],path[j],Color("98ffdb"))
  for b in sim.u.values():
   if struck.has(b.id) or b.p.distance_squared_to(a.p)>625. or not enemy(sim,a,b): continue
   var near=Geometry2D.get_closest_point_to_segment(b.p,path[j-1],path[j])
   if near.distance_to(b.p)>1.1+rad+b.r: continue
   struck[b.id]=true
   sim.hurt(a,b,100*a.power)
 a.swing_until=sim.clock+.32

static func blink(sim,a,q):
 var start=a.p
 var dir=start.direction_to(q)
 for i in range(1,33):
  var next=start+dir*minf(i*.25,start.distance_to(q))
  if not sim.Vale.Isles.walkable(next) or not sim.Fort.constrain(sim,a,next).is_equal_approx(next) or sim.overlaps_solid(a,next): break
  a.p=next
  if a.p.is_equal_approx(q): break
 a.goal=a.p
 a.target=-1
 sim.navigation.routes.erase(a.id)
 sim.fx(start,a.p,Color("be94ff"))
 sim.fx(a.p,a.p,Color("c493ff"),1.5)

static func advance(sim,a):
 if a.hp<=0: return
 if a.dance_until>0:
  if a.blind>0 or locked(sim,a): a.dance_until=0.
  else:
   while a.beats<8 and sim.clock+.00001>=a.dance_until-DANCE+(a.beats+1)*.5:
    area(sim,a,5.+a.dance_bonus,21+9*a.beats)
    a.beats+=1
   if a.beats==8: a.dance_until=0.
 if a.shadow_until>0 and sim.clock+.00001>=a.shadow_until:
  a.shadow_until=0.
  var dir=Vector2(sin(a.face),cos(a.face))
  for angle in [-.785,0.,.785]: sim.fx(a.p,a.p+dir.rotated(angle)*9.,Color("bf91ff"))
  for b in sim.u.values():
   if a.echo>0 and enemy(sim,a,b) and b.p.distance_to(a.p)<=9.+b.r and dir.dot(a.p.direction_to(b.p))>=.707:
    sim.hurt(a,b,a.echo)
  a.echo=0.

static func cast(sim,a,i,q,rad,path=PackedVector2Array()):
 var dir=a.p.direction_to(q) if q!=a.p else Vector2(sin(a.face),cos(a.face))
 a.face=atan2(dir.x,dir.y)
 a.cd[i]=cooldown(a,i)
 if front(a):
  match i:
   0: area(sim,a,CRY_RANGE[cry_index(a)]+rad,0,0)
   1: area(sim,a,5.+rad,55,1)
   2:
    a.guard_dir=dir
    a.guard_until=sim.clock+GUARD_TIME
   3:
    a.guard_until=0.
    a.dance_until=sim.clock+DANCE
    a.dance_bonus=rad
    a.beats=0
 else:
  match i:
   0:
    a.swift_until=sim.clock+4.
    a.wait=minf(a.wait,sim.STATS.warrior[4]/SWIFT)
   1: slash(sim,a,path if path.size() else [q],rad)
   2: blink(sim,a,q)
   3:
    a.shadow_until=sim.clock+SHADOW
    a.echo=0.
 return true
