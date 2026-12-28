from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('wizard',('const Arcana=', 'const Resonance=preload("res://resonance.gd")\nconst Arcana='),
('["Ward","Rift","Golem","Citadel"]','["Runic Ward","Fault Line","Rune Golem","Citadel"]'),
('["Surge","Tempest","Wildling","Snare"]','["Surge","Chain Storm","Stormheart","Thunder Cage"]'),
('[7,6,21,14],[6,4,11,12]', '[8,8,22,36],[7,6,23,40]'),
('["Heal 45 HP and shield allies for 1.5s.","Deal 75 damage and slow foes for 3s.","Summon a golem on open ground for 16s.","Raise a reinforced V-shaped wall for 12s."],','''["Heal 45 and shield for 1.5s. Runes repeat it.","75 damage and a 3s slow. Runes add a stun.",
  "Summon a walking rune for 16s on open ground.","Build five rune walls in a V for 12s."],'''),
('["Heal 50 HP and hasten allies for 3s.","Deal 85 damage and drain up to 45 HP.","Awaken a fast treant for 18s.","Curve a wall around your target for 6s."]]', '''["Heal 50 and hasten for 3s. Jumps to allies.","Hit for 85, drain up to 45 and arc to two foes.",
  "Awaken a tree for 18s. Double nearby jumps.","Trap foes in an arc with three lightning pulses."]]'''),
(' var reach=HEAL_RADIUS[race]+rad',''' var reach=HEAL_RADIUS[race]+rad
 var runes=Resonance.ring(sim,a,q,reach) if race==Roster.Race.DWARF else []
 var hits={}'''),
('  if b.t!=a.t or not sim.active(b) or b.p.distance_to(q)>reach+b.r: continue','''  if b.t!=a.t or not sim.active(b): continue
  if b.p.distance_to(q)>reach+b.r and (sim.solid(b) or not Resonance.covers(runes,b.p)): continue
  if not sim.solid(b): hits[b.id]=true'''),
('static func resolve(sim,a,strike):',''' if race==Roster.Race.ORC: Resonance.arc(sim,a,q,hits,true,1.)

static func resolve(sim,a,strike):'''),
(' var drain=0.', ''' var drain=0.
 var hits={}
 var runes=Resonance.ring(sim,a,strike.p,strike.r) if race==Roster.Race.DWARF else []'''),
('  if mobile and race==Roster.Race.DWARF and b.get("shadow_until",0.)<=sim.clock: b.slow_until=maxf(b.get("slow_until",0.),sim.clock+3.)','''  if mobile and race==Roster.Race.DWARF and b.get("shadow_until",0.)<=sim.clock and sim.Warrior.can_contact(sim,a,b):
   b.slow_until=maxf(b.get("slow_until",0.),sim.clock+3.)
   if Resonance.covers(runes,b.p): sim.Warrior.control(sim,a,b,false)'''),
('  if mobile and race==Roster.Race.ORC: drain+=minf(25.,before-b.hp)','''  if mobile and race==Roster.Race.ORC and before>b.hp:
   hits[b.id]=true
   drain+=minf(25.,before-b.hp)
 if hits: Resonance.arc(sim,a,strike.p,hits,false,strike.damage/DAMAGE[race])'''),
('   var count=0','   var walls=[]'),('    count+=1\n   if count==0:', '    walls.append(wall.id)\n   if not walls:'),(' return sim.note(a,"No open ground for a wall")\n return true',' return sim.note(a,"No open ground for a wall")\n   if race==Roster.Race.ORC: Resonance.storm(sim,a,q,walls)\n return true'))
p=Path('match.gd')
s=p.read_text()
i=s.index('  if enemy.hp<=0: return gap\n  if a.cd[2]')
j=s.index(' if a.role==1:',i)
p.write_text(s[:i]+'''  Wizard.Resonance.bot(self,a,enemy,gap)
'''+s[j:])
change('match',('  if clock+.00001<strike.ends or not strikes.has(strike): continue','''  if strike.has("anchors") and Wizard.Resonance.grounded(self,strike):
   strikes.erase(strike)
   continue
  if clock+.00001<strike.ends or not strikes.has(strike): continue'''),('  if strike.has("dragon"):', '''  if strike.has("anchors"):
   Wizard.Resonance.thunder(self,caster,strike)
   continue
  if strike.has("dragon"):'''))
