from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("wizard",
('const TITLES=["Grove Sage","Archon"', 'const Forest=preload("res://forest.gd")\nconst TITLES=["Grove Sage","Wildkeeper"'),
('["Bloom","Spark","Elder oak","Bastion"]','["Healing Cloud","Trapping Roots","Clearing Restoration","Raise of the Forest"]'),
('[[5,4,12,9],[5,4,12,9]', '[[5,4,12,9],Forest.TIMES'),
('["Heal 60 HP within 8 m.","Deal 132 damage in a tight 2.5 m circle.","Awaken a 360 HP elder for 22s.","Raise a wide five-piece wall for 7s."]','''["Channel healing rain for 4s within 7 m.","Draw with E. Roots grow after 5s and persist.","Meditate near trees or water. Restore HP and MP.","Awaken all unguarded trees within 10 m for 30s."]'''),
('static func begin(sim,a,action,p):','''static func cost(a,action):
 return 0 if action==Cmd.THIRD and Forest.elf(a) else COST

static func begin(sim,a,action,p,path=PackedVector2Array()):'''),
('if a.mana<COST: return sim.note','if a.mana<cost(a,action): return sim.note'),
(' if action==Cmd.THIRD:\n  var site',''' var woodland=Forest.elf(a) and not shifted
 if woodland:
  if not Forest.prepare(sim,a,spell,path): return
  q=spell.q
 elif action==Cmd.THIRD:
  var site'''),
(' if action==Cmd.ULTIMATE and not layout',' if not woodland and action==Cmd.ULTIMATE and not layout'),
(' if action==Cmd.SECONDARY:\n  sim.windup',' if action==Cmd.SECONDARY and not woodland:\n  sim.windup'),
(' if sim.clock+.00001<spell.ends: return',''' if spell.has("pulses"): return Forest.channel(sim,a,spell)
 if sim.clock+.00001<spell.ends: return'''),
(' else: success=release(sim,a,spell)',''' elif Forest.elf(a):
  success=Forest.grow(sim,a,spell) if spell.slot==1 else Forest.raise_forest(sim,a,spell)
 else: success=release(sim,a,spell)'''))
change("match",
(' "guard":[120',' "vine":[240,0,0,0,1,.85],"guard":[120'),
(' if b.k=="wall": return\n var hero',' if b.k in ["wall","vine"]: return\n var hero'),
('  if action!=Cmd.SECONDARY or a.role!=Roster.WARRIOR or Warrior.front(a) or path.size()>Warrior.SAMPLES: return','''  if action!=Cmd.SECONDARY or path.size()>Warrior.SAMPLES: return
  if not ((a.role==Roster.WARRIOR and not Warrior.front(a)) or (a.role==Roster.WIZARD and Wizard.Forest.elf(a))): return'''),
('return Wizard.begin(self,a,i,p)','return Wizard.begin(self,a,i,p,path)'),
(' if b.id==a.id or b.hp<=0 or b.k in ["water","whelp"]',' if b.id==a.id or b.hp<=0 or b.k in ["water","whelp","vine"]'),
('  interrupt(b)\n  if a.id','''  interrupt(b)
  if b.k=="wizard" and b.spell.get("pulses",-1)>=0 and b.spell.slot==Cmd.THIRD: Wizard.cancel(self,b)
  if a.id'''),
(' if a.k in SITES:\n  Vale.refresh', ' if a.k=="vine":\n  a.wait=maxf(0.,a.wait-dt)\n  return Wizard.Forest.tick(self,a)\n if a.k in SITES:\n  Vale.refresh'),
('  Wizard.bot_response(self,a,enemy,gap)','  Wizard.bot_response(self,a,enemy,gap)\n  if Wizard.Forest.elf(a):\n   Wizard.Forest.bot(self,a,enemy,gap)\n   return gap'),
(' if hero and not player and a.role==2 and a.cd[0]', ''' if hero and not player and a.role==2 and Wizard.Forest.elf(a) and a.cd[2]<=0 and a.mana<20 and clock>=a.get("recover_at",0.) and Wizard.Forest.sanctuary(self,a.p):
  command(a.id,2,a.p)
  if a.spell: return
 if hero and not player and a.role==2 and a.cd[0]'''))
change("vale",(' if site.stock==0:\n  site.ready_at',''' if site.stock==0:
  if site.get("sapling",false):
   site.hp=0.
   sim.navigation.invalidate()
   return
  site.ready_at'''))
change("team_view",('"slow_until","pressure"','"outline","slow_until","pressure"'))
change("replication",("VERSION=18","VERSION=19"))
change("game",(' if i==Cmd.SECONDARY and player_role==Roster.WARRIOR and not Match.Warrior.front(sim.u[me]):',''' var trace_blade=player_role==Roster.WARRIOR and not Match.Warrior.front(sim.u[me])
 var trace_roots=player_role==Roster.WIZARD and not e.shift_pressed and sim.Wizard.Forest.elf(sim.u[me])
 if i==Cmd.SECONDARY and (trace_blade or trace_roots):'''),
('if spell.action==Cmd.ULTIMATE else []','if spell.action==Cmd.ULTIMATE and not sim.Wizard.Forest.elf(caster) else []'),
('  var walls=sim.Wizard.layout(sim,caster,q,true)', '''  if sim.Wizard.Forest.elf(caster):
   world.spell_preview={q=q,walls=[],site={},forest=true,raising=Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)}
   return
  var walls=sim.Wizard.layout(sim,caster,q,true)'''))
change("warrior",(' if b.k in ["dragon","king","warship","transport"]',' if b.k in ["dragon","king","warship","transport","vine"]'))
change("playtest/controller",(' if a.mana<20: return false',''' if slot==2 and m.Wizard.Forest.elf(a):
  if m.Wizard.Forest.sanctuary(m,a.p): issue(m,2,2,a.p)
  return not a.spell.is_empty()
 if a.mana<20: return false'''),('   if m.Wizard.layout(m,a,point,true).any','''   if m.Wizard.Forest.elf(a):
    if m.Wizard.Forest.forest(m,point): issue(m,2,slot,point)
   elif m.Wizard.layout(m,a,point,true).any'''))
