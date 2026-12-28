from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('match',('const Shooter=', 'const Gear=preload("res://arsenal.gd")\nconst Shooter='),('  if strike.has("anchors"):\n   Wizard.Resonance','  if strike.has("orb") or strike.has("cloud"):\n   Gear.resolve(self,caster,strike)\n   continue\n  if strike.has("anchors"):\n   Wizard.Resonance'),('func seen(p,t):','''func visible_to(b,t):
 if b.t==t: return true
 for viewer in u.values():
  if viewer.t!=t or viewer.hp<=0: continue
  var d=viewer.p.distance_to(b.p)
  if d<sight_radius(viewer) and not Gear.concealed(b,d) and not Gear.obscured(strikes,viewer.p,b.p): return true
 return false

func seen(p,t):'''),(' if action>=Cmd.EQUIP and action<=Cmd.JUMP:', ' if (action>=Cmd.EQUIP and action<=Cmd.JUMP) or action>=Cmd.SELECT:'),('    0: windup(a,q,5+rad,120,.95)\n    1: burst(a,q,6+rad,0,false,true)','''    0,1:
     # Local bot orders pay from the same finite belt.
     if a.ammo[i+2]<=0: return
     a.ammo[i+2]-=1
     strikes.append({source=a.id,p=q,origin=a.p,r=5+i+rad,orb=i+2,ends=clock+.95,duration=.95,damage=Gear.DAMAGE[i+2]*a.power*Gear.multiplier(a,i+2)})'''),('     if a.weapon>=2 or a.loading>0 or a.drawing>0: return','     if a.weapon in Gear.BOMBS: return Shooter.throw_orb(self,a,true)\n     if a.loading>0 or a.drawing>0: return'),(' if a.weapon>=2 or a.ammo',' if a.weapon in Gear.BOMBS or a.ammo'),(' var rifle=a.weapon==1',' var weapon=a.weapon'),(' var dist = 55. if rifle else 36.',' var dist=Gear.RANGE[weapon]'),('  hurt(a,target,(81 if rifle else 24)*a.power*(2.25 if head else 1.))','  hurt(a,target,Gear.DAMAGE[weapon]*Gear.multiplier(a,weapon)*a.power*(2.25 if head else 1.))'),('  if target.hp<before or target.k not in ["dragon","whelp"]: Shooter.impact','  if target.hp<before: Shooter.impact'),(' a.wait=1.1 if rifle else STATS.shooter[4]',' a.wait=Gear.RATE[weapon]'),(' if a.k=="shooter": Shooter.step(a,dt,clock)',''' if a.k=="shooter":
  Shooter.step(a,dt,clock)
  if clock>=a.get("supply_at",0.):
   a.supply_at=clock+.35
   Gear.restock(self,a)
   if not player: Shooter.bot_supply(self,a)'''),('  if a.fire: Shooter.trigger(self,a)','  if a.fire or a.buffer_until>=clock: Shooter.trigger(self,a)'),('not seen(u[a.target].p,a.t)','not visible_to(u[a.target],a.t)'),('  if d>aggro and','  if Gear.concealed(b,d+b.r) or Gear.obscured(strikes,a.p,b.p): continue\n  if d>aggro and'),('  elif enemy.k=="shooter": height+=enemy.lift-.53*enemy.duck','  elif enemy.k=="shooter": height=lerpf(height-.53*enemy.duck,.4,enemy.crawl)+enemy.lift'))
p=Path("match.gd")
s=p.read_text()
i=s.index("  var h = 7 if b.k")
j=s.index(" var end = start+a.aim*dist",i)
s=s[:i]+'''  var floor_y=0. if b.k in ["siege","warship","transport","whelp"] else Arcana.elevation(crowns,b.p)
  var critical=INF
  var entry=INF
  if b.id<Roster.SIZE:
   floor_y+=b.get("lift",0.)
   var neck=floor_y+Gear.head_height(b)-.11
   var forward=Vector2(sin(b.face),cos(b.face))*b.get("crawl",0.)
   critical=Gear.contact(start,a.aim,b.p+forward*.95,.34,neck,neck+.55)
   entry=Gear.contact(start,a.aim,b.p,b.r,floor_y,neck)
   if forward.length_squared()>.01:
    for side in [-1.,1.]:
     entry=minf(entry,Gear.contact(start,a.aim,b.p+forward*side*.53,b.r,floor_y,neck))
  else:
   var height=7. if b.k=="palace" else (4. if solid(b) or b.k=="treant" else 1.8)
   if b.k=="dragon": height=4.9
   if b.k=="whelp":
    floor_y=Dragon.height(b,clock)-.72
    height=1.44
   entry=Gear.contact(start,a.aim,b.p,b.r,floor_y,floor_y+height)
   if b.k!="whelp" and not solid(b) and start.y+a.aim.y*entry>floor_y+height*.69: critical=entry
  if minf(entry,critical)>=dist: continue
  dist=minf(entry,critical)
  target=b
  head=critical<=entry
'''+s[j:]
p.write_text(s)
change("sight",("const CELL=",'''const Gear=preload("res://arsenal.gd")
var smoke=[]
const CELL='''),(' observers.clear()',' smoke=sim.strikes.filter(func(s): return s.get("cloud",false))\n observers.clear()'),('func contains(p:Vector2)','''func detects(unit):
 if not unit.get("prone",false) and smoke.is_empty(): return contains(unit.p)
 for i in cells.get(Vector2i(floori(unit.p.x/CELL),floori(unit.p.y/CELL)),[]):
  var d=observers[i].distance_squared_to(unit.p)
  if d>=radii[i] or (unit.get("prone",false) and d>Gear.DETECT*Gear.DETECT): continue
  if not Gear.obscured(smoke,observers[i],unit.p): return true
 return false

func contains(p:Vector2)'''))
change("team_view",('"lift","duck"','"lift","duck","prone","crawl"'),('var seen=sight.contains(b.p)','var seen=sight.detects(b)'),('if source and (source.t==team or sight.contains(strike.p)):','if source and (strike.get("cloud",false) or source.t==team or sight.contains(strike.p)):'),('   if strike.get("school"', '''   if strike.get("cloud",false): warning.cloud=true
   if strike.has("orb"):
    warning.orb=strike.orb
    if source.t==team or sight.detects(source): warning.origin=strike.origin
   if strike.get("school"'''))
change("scouting",("sight.contains(b.p)","sight.detects(b)"))
change("warrior",("sim.seen(b.p,a.t)","sim.visible_to(b,a.t)"))
change("guardians",(" for b in sim.opponents_of(2,site.p,LEASH):"," for b in sim.opponents_of(2,site.p,LEASH):\n  if sim.Gear.concealed(b,b.p.distance_to(g.p)) or sim.Gear.obscured(sim.strikes,g.p,b.p): continue"))
change("bots",('  if not human and a.weapon>=2: sim.Shooter.equip(a,a.previous if a.previous<2 else 0)','  a.prone=false\n  if not human and a.weapon in sim.Gear.BOMBS: sim.Shooter.equip(a,0)'),('sim.seen(b.p,t)','sim.visible_to(b,t)'))
change("navy",("sim.seen(b.p,ship.t)","sim.visible_to(b,ship.t)"))
change("tactical_map",("game.world.in_sight(b.p) if team==game.world.sight_team else game.sim.seen(b.p,team)","game.world.sight.detects(b) if team==game.world.sight_team else game.sim.visible_to(b,team)"))
change('tutorial',('a.weapon>=2','a.weapon in sim.Gear.BOMBS'),('Switch with 1–4','Switch with 1–9'))
