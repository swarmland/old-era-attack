from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("commands",("GALE_TONIC=59,","GALE_TONIC=59, MEND=60,"),("if action==CANCEL_CAST or","if action in [CANCEL_CAST,MEND] or"))
change("replication",("VERSION=19","VERSION=20"))
change("wizard",
('const Forest=', 'const Arcana=preload("res://arcana.gd")\nconst Forest='),
('["Grove Sage",','["Arcanist",'),
('["Mend","Nova","Awaken","Rampart"]','["Destruction","Fireball","Arcane Shield","Mountains"]'),
('[[5,4,12,9],Forest.TIMES','[Arcana.TIMES,Forest.TIMES'),
('["Heal 85 HP within 5 m.","Deal 95 damage in a 5 m circle.","Turn a tree into a treant for 38s.","Raise a straight wall for 10s."]','''["Drain both teams. Q again to heal at the cursor.","Deal 110 damage in a 5 m blast.",
  "Reflect 40% of incoming damage for 30s.","Raise a peak for 30s. R collapses it on both teams."]'''),
('const DAMAGE=[95,','const DAMAGE=[110,'),
(' var shifted=action>=Cmd.FROST',''' if a.hp<=0 or a.blind>0: return
 var human=Arcana.human(a)
 if human and Arcana.reissue(sim,a,action,p): return true
 if action==Cmd.MEND and not human: return
 var shifted=action>=Cmd.FROST'''),
(' if a.hp<=0 or a.blind>0 or a.cd[slot]>0 or a.spell: return',' if action==Cmd.MEND: slot=0\n if a.cd[slot]>0 or a.spell: return'),
('var q=a.p if action==Cmd.FROST','var q=a.p if action in [Cmd.FROST,Cmd.MEND]'),
(' var spell={action=action',' if human and not shifted: seconds=Arcana.CAST[slot]\n var spell={action=action'),
(' if woodland:\n  if not Forest.prepare', ''' if human and not shifted:
  if slot==0:
   spell.charge=0.
   spell.ticks=0
  elif slot==3 and not Arcana.valid_peak(sim,q): return sim.note(a,"Choose land away from other peaks")
 elif woodland:
  if not Forest.prepare'''),
('if not woodland and action==Cmd.ULTIMATE','if not human and not woodland and action==Cmd.ULTIMATE'),
(' if a.spell.action==Cmd.SECONDARY:', ''' if a.spell.get("charge",0.)>0 and a.hp>0:
  a.orb=a.spell.charge
  a.orb_end=sim.clock+12.
 if a.spell.action==Cmd.SECONDARY:'''),
(' if spell.has("pulses"):', ' if spell.has("charge"): return Arcana.channel(sim,a,spell)\n if spell.has("pulses"):'),
(' if spell.action>=Cmd.FROST: success=', ''' if spell.action==Cmd.MEND:
  a.hp=minf(a.cap,a.hp+85.)
  sim.fx(a.p,a.p,Color.AQUAMARINE,1.5)
  success=true
 elif spell.action>=Cmd.FROST: success='''),
(' elif Forest.elf(a):',' elif Arcana.human(a): success=Arcana.release(sim,a,spell)\n elif Forest.elf(a):'))
change('match',
('const Wizard=','const Arcana=preload("res://arcana.gd")\nconst Wizard='),
(' if b.k in ["wall","vine"]: return',''' if a.t==b.t:
  if b.id<Roster.SIZE:
   b.streak=0
   b.deaths+=1
   contributors.erase(b.id)
   support.erase(b.id)
  return
 if b.k in ["wall","vine"]: return'''),
('  if mage.spell: Wizard.advance(self,mage)','  Arcana.update(self,mage)\n  if mage.spell: Wizard.advance(self,mage)'),
('func hurt(a,b,d):','func hurt(a,b,d,area_risk=false,reflected=false):'),
('or a.t==b.t or b.get("shadow_until"','or (a.t==b.t and not area_risk) or b.get("shadow_until"'),
(' if a.has("summoner"): a=u[a.summoner]', ' var attacker=a\n if a.has("summoner"): a=u[a.summoner]'),
(' if a.get("shadow_until",0.)>clock and not solid(b):',''' var reflection=0.
 if b.get("arcane_end",0.)>clock:
  if not reflected and attacker.t!=b.t and not solid(attacker): reflection=d*.4
  d*=.6
 if a.get("shadow_until",0.)>clock and not solid(b):'''),
('  if a.id<Roster.SIZE:\n   if not contributors','  if a.id<Roster.SIZE and a.t!=b.t:\n   if not contributors'),
(' if b.hp>0: return\n fx(b.p,b.p',' if reflection>0: hurt(b,attacker,reflection,false,true)\n if b.hp>0: return\n fx(b.p,b.p'),
('  if b.role==Roster.WIZARD: Wizard.cancel(self,b)','''  if b.role==Roster.WIZARD:
   Wizard.cancel(self,b)
   for key in ["arcane_end","orb","orb_end"]: b.erase(key)'''),
('  Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER:', '  Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER,Cmd.MEND:'),
(' if speed>0: speed*=Vale.speed(a.p)',''' if speed>0: speed*=Vale.speed(a.p)
 if a.k=="siege" and Arcana.elevation(crowns,a.p)>0: speed*=.4'''),
(' if injured: command(a.id,0,injured.p)',''' if injured:
  if not Arcana.human(a) or Arcana.orb_ready(a,clock): command(a.id,0,injured.p)
  elif a.hp<a.cap*.6: command(a.id,Cmd.MEND,a.p)'''),
('  if Wizard.Forest.elf(a):','''  if Arcana.human(a):
   Arcana.bot(self,a,enemy,gap)
   return gap
  if Wizard.Forest.elf(a):'''))
change("game",('  if i==0: issue(0,sim.u[me].p)','  if i==0: issue(Cmd.MEND if sim.Arcana.human(sim.u[me]) else 0,sim.u[me].p)'),
('if spell.action==Cmd.ULTIMATE and not sim.Wizard.Forest.elf(caster)','if spell.action==Cmd.ULTIMATE and not sim.Wizard.Forest.elf(caster) and not sim.Arcana.human(caster)'),
('  if sim.Wizard.Forest.elf(caster):','''  if sim.Arcana.human(caster):
   world.spell_preview={q=q,walls=[],site={},arcana=true,raising=Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)}
   return
  if sim.Wizard.Forest.elf(caster):'''))
change('team_view',('"outline","slow_until"','"outline","arcane_end","slow_until"'),
(' # Gate health',''' if enemy.has("summit"):
  var peak=enemy.summit
  for observer in units:
   if observer.t==team and observer.hp>0 and observer.p.distance_to(peak.p)<=sim.sight_radius(observer)+sim.Arcana.RANGE:
    view.crowns[1-team].summit=peak
    break
 # Gate health'''))
