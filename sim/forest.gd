extends RefCounted
const Progress=preload("res://sim/progression.gd")
const Roster=preload("res://sim/roster.gd")
const Cmd=preload("res://sim/commands.gd")
const CAST=[4.,5.,5.,2.]
const TIMES=[13,24,28,60]
const RAIN=7.
const REST=6.
const RAISE=10.
const MAX_RADIUS=10.
const TREE_COUNT=3
const PULSE=.5

static func elf(a):
 return a.lineage==Roster.Race.ELF

static func sanctuary(sim,p):
 for b in sim.u.values():
  if b.k in ["tree","water"] and b.hp>0 and p.distance_squared_to(b.p)<=REST*REST: return true
 return sim.Vale.submerged(p)

static func forest(sim,q,radius=RAISE):
 var trees=[]
 for b in sim.u.values():
  if b.k=="tree" and b.hp>0 and b.p.distance_squared_to(q)<=radius*radius and not sim.Vale.guarded(sim,b):
   trees.append(b)
 return trees

# Both preview and authority close the drawn outline into a convex patch.
static func patch(sim,a,q,path):
 var points=PackedVector2Array()
 for p in path: points.append(sim.Wizard.aim(sim,a,p))
 if points.size()>=3:
  var hull=Geometry2D.convex_hull(points)
  if hull.size()>=4:
   hull.resize(hull.size()-1)
   var center=Vector2.ZERO
   for p in hull: center+=p
   center/=hull.size()
   var area=0.
   for i in hull.size():
    hull[i]=center+(hull[i]-center).limit_length(MAX_RADIUS)
   for i in hull.size(): area+=(hull[i]-center).cross(hull[(i+1)%hull.size()]-center)
   if absf(area)>=16.: return {center=center,outline=hull}
 var circle=PackedVector2Array()
 for i in 20: circle.append(q+Vector2.from_angle(TAU*i/20.)*6.5)
 return {center=q,outline=circle}

static func valid_ground(sim,p):
 if not sim.Vale.Isles.walkable(p) or sim.Rescue.reserved(p,1.): return false
 for b in sim.u.values():
  if b.hp<=0: continue
  if b.k=="vine" and b.p.distance_squared_to(p)<36.: return false
  if sim.solid(b) and b.p.distance_to(p)<b.r+.7: return false
 return true

static func prepare(sim,a,spell,path):
 spell.duration=CAST[spell.slot]
 spell.ends=sim.clock+spell.duration
 match spell.slot:
  Cmd.PRIMARY,Cmd.THIRD:
   if spell.slot==Cmd.THIRD:
    if not sanctuary(sim,a.p): return sim.note(a,"Meditate within 6 m of a tree or water")
    spell.q=a.p
   spell.pulses=0
  Cmd.SECONDARY:
   var zone=patch(sim,a,spell.q,path)
   if not valid_ground(sim,zone.center): return sim.note(a,"Choose open land away from other roots")
   spell.q=zone.center
   spell.outline=zone.outline
  Cmd.ULTIMATE:
   if not forest(sim,spell.q): return sim.note(a,"Aim at unguarded trees")
 return true

static func channel_radius(spell):
 return REST if spell.slot==Cmd.THIRD else RAIN+spell.rad

# The public effect is independent of private pulse counts and cast targets.
static func shower(mage):
 if mage.has("shower"): return mage.shower
 var spell=mage.get("spell",{})
 if mage.hp<=0 or not spell.has("pulses"): return {}
 return {p=spell.q,r=channel_radius(spell),rest=spell.slot==Cmd.THIRD}

static func pulse(sim,a,s):
 var rest=s.slot==Cmd.THIRD
 var radius=channel_radius(s)
 for b in sim.u.values():
  if b.t!=a.t or not sim.active(b) or sim.solid(b) or b.k=="vine" or s.q.distance_squared_to(b.p)>radius*radius: continue
  var amount=24. if b.id>=Roster.SIZE or b.id==a.id else 48.
  if rest: amount=85. if b.id==a.id else 16.
  if b.hp<b.cap: sim.helped(a,b)
  b.hp=minf(b.cap,b.hp+amount)
  if rest and b.k=="wizard": b.mana=minf(100.,b.mana+9.)
 sim.fx(s.q,s.q,Color("8df4bb") if rest else Color("89eaff"),radius)

static func channel(sim,a,s):
 if s.slot==Cmd.THIRD and not sanctuary(sim,a.p):
  sim.Wizard.cancel(sim,a)
  return
 while s.pulses<int(s.duration/PULSE) and sim.clock+.00001>=s.ends-s.duration+PULSE*(s.pulses+1):
  if s.pulses==0:
   if s.slot==Cmd.PRIMARY: a.mana-=sim.Wizard.COST
   a.cd[s.slot]=Progress.cooldown(a,s.slot,TIMES[s.slot])
  pulse(sim,a,s)
  s.pulses+=1
 if sim.clock+.00001>=s.ends: a.spell={}

static func grow(sim,a,s):
 if not valid_ground(sim,s.q): return sim.note(a,"The root site is blocked")
 var vine=sim.spawn("vine",a.t,s.q)
 vine.outline=s.outline
 vine.summoner=a.id
 vine.power=a.power
 var count=0
 for i in 24:
  var p=s.q.lerp(s.outline[((i*7)%24)*s.outline.size()/24],.74)
  if not sim.open_space(p,1.45) or sim.Rescue.reserved(p,1.45) or not sim.clamp_map(p).is_equal_approx(p): continue
  var tree=sim.spawn("tree",2,p)
  tree.sapling=true
  tree.capacity=45
  tree.stock=45
  count+=1
  if count==TREE_COUNT: break
 sim.fx(s.q,s.q,Color("7ebb46"),3.)
 return true

static func tick(sim,vine):
 if vine.wait>.00001: return
 vine.wait=PULSE
 for b in sim.opponents_of(vine.t,vine.p,MAX_RADIUS+.01):
  if b.hp<=0 or sim.solid(b) or b.k in ["vine","warship","transport","whelp"] or b.get("shadow_until",0.)>sim.clock: continue
  if b.get("roots_until",0.)>sim.clock+.00001 or not Geometry2D.is_point_in_polygon(b.p,vine.outline): continue
  if not sim.Fort.permitted(sim,vine,b): continue
  b.roots_until=sim.clock+PULSE
  b.slow_until=maxf(b.get("slow_until",0.),sim.clock+.65)
  sim.hurt(vine,b,10.*vine.power)

static func raise_forest(sim,a,s):
 var trees=forest(sim,s.q)
 if not trees: return sim.note(a,"No trees left in reach")
 for tree in trees:
  tree.hp=0.
  var unit=sim.spawn("treant",a.t,tree.p)
  unit.summoner=a.id
  unit.school=a.lineage
  unit.life=30.
  unit.cap=220.
  unit.hp=unit.cap
  sim.fx(tree.p,tree.p,Color("9dec6a"),1.6)
 sim.navigation.invalidate()
 return true

static func bot(sim,a,enemy,gap):
 if a.spell: return
 if a.hp<a.cap*.55 and Progress.ready(a,0) and a.mana>=20:
  sim.command(a.id,0,a.p)
  return
 if Progress.ready(a,3) and a.mana>=20 and a.get("forest_check",0.)<=sim.clock:
  a.forest_check=sim.clock+1.
  var q=sim.Wizard.aim(sim,a,enemy.p)
  if forest(sim,q).size()>=2:
   sim.command(a.id,3,q)
   return
 if Progress.ready(a,1) and a.mana>=20 and gap<17 and not sim.solid(enemy) and a.get("root_check",0.)<=sim.clock:
  a.root_check=sim.clock+2.
  sim.command(a.id,1,a.p.lerp(enemy.p,.25) if enemy.k in ["soldier","cavalry","scout"] else enemy.p)
