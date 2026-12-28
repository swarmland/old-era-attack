from pathlib import Path
p=Path('warrior.gd')
s=p.read_text().replace('const WINDOW=6.', '''const WINDOW=6.
const GUARD_TIME=.5
const GUARD_HALF_ANGLE=PI/3.
const GUARD_LIMIT=100.
const GUARD_HINT="Aim F toward a hero. For 0.5s, the first hit in a 120° arc deals half damage (up to 100 blocked before shields) and grants one Momentum."''')
s=s.replace('a.merge({lineage=a.t,claimed=false,swing_until=0.,momentum=0,expires=0.,frenzy=0.,empowered_until=0.})','a.merge({lineage=a.t,claimed=false})\n reset(a)').replace(' a.empowered_until=0.',''' a.empowered_until=0.
 a.guard_until=0.
 a.guard_dir=Vector2.ZERO
 a.counter_until=0.''')
s=s.replace(' a.momentum=mini(MAX_STACKS,a.momentum+1)',''' gain_momentum(sim,a)

static func gain_momentum(sim,a):
 if a.expires<=sim.clock: a.momentum=0
 a.momentum=mini(MAX_STACKS,a.momentum+1)''')
s=s.replace('static func aid(','''# The arc stays where F was aimed, even if an automatic swing turns the model.
static func guard(sim,a,source,amount):
 if amount<=0 or a.guard_until<=sim.clock or source.id>=Roster.SIZE: return amount
 if a.guard_dir.dot(a.p.direction_to(source.p))<cos(GUARD_HALF_ANGLE)-.00001: return amount
 a.guard_until=0.
 a.counter_until=sim.clock+.7
 gain_momentum(sim,a)
 sim.fx(a.p,a.p,Color("ffda81"),1.6)
 return amount-minf(GUARD_LIMIT,amount*.5)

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
  if b and b.hp>0 and a.p.distance_to(b.p)<=2.+rad+b.r and not sim.blocked(a,b):
   a.target=lock

static func aid(''')
i=s.index('  1:\n   var start=a.p')
s=s[:i]+'''  1: rush(sim,a,q,rad)
  2:
   a.guard_dir=a.p.direction_to(q) if q!=a.p else Vector2(sin(a.face),cos(a.face))
   a.guard_until=sim.clock+GUARD_TIME
'''+s[s.index('   match race:',i):]
s=s.replace('  if mobile:\n   units+=1','''  if mobile:
   if not sim.Fort.permitted(sim,a,b): continue
   if b.k in ["dragon","whelp"] and a.p.distance_to(sim.Dragon.DEN)>sim.Dragon.RADIUS: continue
   units+=1''')
p.write_text(s)
p=Path('match.gd')
s=p.read_text().replace(' if a.has("summoner"): a=u[a.summoner]', ' if b.k=="warrior": d=Warrior.guard(self,b,a,d)\n if a.has("summoner"): a=u[a.summoner]',1)
i=s.index(' if a.role==0:',s.index('func move_order'))
s=s[:i]+''' if a.role==0: a.target=Warrior.pick(self,a,p)
'''+s[s.index(' return\n\nfunc purchase',i):]
s=s.replace('a.hp<a.cap*.65 or a.lineage==Roster.Race.ORC): command(a.id,2,a.p)','a.hp<a.cap*.65 or a.lineage==Roster.Race.ORC): command(a.id,2,enemy.p)')
p.write_text(s)
