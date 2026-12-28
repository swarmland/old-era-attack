from pathlib import Path
p=Path('stronghold.gd')
s=p.read_text().replace('watch=[],alarm=0.,','watch=[],alarm=0.,rally_home=0.,').replace('sim.announce("Secured rich "+site.k,a.t)','sim.announce("Secured rich "+sim.Vale.RESOURCES[sim.SITES.find(site.k)],a.t)')
s=s.replace('static func alarm(sim,t):','''# A human King can call the AI home, but human teammates always choose
# whether to answer. Recall remains interruptible for both.
static func call_home(sim,t):
 var f=sim.crowns[t].fort
 if f.alarm<=sim.clock: return
 f.rally_home=f.alarm
 for i in 3:
  var ally=sim.u[4*t+i]
  if sim.humans.has(ally.id):
   sim.note(ally,"King requests defense   ·   B to recall")
  else:
   sim.Bots.release_rally(sim,ally.id)
   ally.escort=-1

static func alarm(sim,t):''')
p.write_text(s)
p=Path('match.gd')
s=p.read_text().replace('     give_order(a.t,0,Fort.point(a.t,Fort.MUSTER),true)','     give_order(a.t,0,Fort.point(a.t,Fort.MUSTER),true)\n     Fort.call_home(self,a.t)')
s=s.replace('if fort.alarm>clock and a.role==2:', 'if fort.alarm>clock and (a.role==2 or fort.rally_home>clock):\n    a.task=Bots.Task.DEFEND').replace('    clearing=true','    clearing=true\n    a.task=Bots.Task.CLEAR').replace('    raiding=true','    raiding=true\n    a.task=Bots.Task.RAID')
s=s.replace('    dest=Fort.point(a.t,Fort.FRONT-2.)','    dest=Fort.point(a.t,Fort.FRONT+3. if fort.rally_home>clock else Fort.FRONT-2.)')
s=s.replace(' Bots.plan(self,team,due and not crowns[team].fort.ready,false)',' Bots.plan(self,team,due and not crowns[team].fort.ready)')
s=s.replace('if b.k=="king" and clock>270 else 0','if b.k=="king" else 0')
s=s.replace('  b.respawn=8. if has(b.t,"palace") else 16.','  b.respawn=8.')
s=s.replace('    if a.respawn<=0 and (a.role!=3 or has(a.t,"palace")):', '    if a.respawn<=0 and a.role!=3:')
s=s.replace('   if b.k=="villager" and b.t==t and b.hp>0 and (not worker or not b.manual): worker=b','   if b.k=="villager" and b.t==t and b.hp>0 and (not worker or not b.manual): worker=b')
p.write_text(s)
p=Path('bots.gd')
s=p.read_text().replace('"Last stand","Rally"','"Defend castle","Rally","Clear camp","Storm gate"').replace('GOVERN, LAST_STAND, RALLY','GOVERN, DEFEND, RALLY, CLEAR, RAID').replace('plan(sim,team,shrine_due,last_stand)','plan(sim,team,shrine_due)').replace('king.task=Task.LAST_STAND if last_stand else Task.GOVERN','king.task=Task.GOVERN')
p.write_text(s)
p=Path('test_bots.gd')
import re
p.write_text(re.sub(r'Bots.plan\(m,0,(true|false),false\)',r'Bots.plan(m,0,\1)',p.read_text()))
p=Path('game.gd')
p.write_text(p.read_text().replace('i not in [11,2,13,sim.Bots','i not in [11,2,13,sim.Fort.REINFORCE,sim.Bots'))
p=Path('hud.gd')
s=p.read_text().replace('if r!=3 else "F   Bring the army home"','if r!=3 else "F   Call army and heroes home"')
s=s.replace('  msg=["Gathers nearby resources"', '  msg=["Gathers nearby resources"').replace('  var enough=bank[index]>=cost and (not extra or bank[2]>=20)','  var enough=bank[index]>=cost and (not extra or bank[2]>=20) and (j!=5 or sim.crowns[a.t].fort.ready)')
s=s.replace('  if b.has("gate") or b.has("royal"):', '  if b.has("gate") or b.has("royal"):')
s=s.replace('  if sim.Fort.living','  if sim.Fort.living')
s=s.replace(' elif f.sites.is_empty(): goal_text=', ' elif f.sites.is_empty(): goal_text=')
s=s.replace('  goal_text="B   Recall to defend the courtyard"', '  goal_text="B   Recall to defend the courtyard"')
s=s.replace('  label(left+22,y+78,"Palace"','  label(left+22,y+78,"Keep"')
p.write_text(s)
p=Path('test_stronghold.gd')
s=p.read_text().replace(' m.command(ally.id,11,ally.p)',''' m.humans[ally.id]=true
 m.command(king.id,2,king.p)
 check(f.rally_home==f.alarm and ally.recall==0 and m.notices.has(ally.id),"King requests help without moving human players")
 m.command(ally.id,11,ally.p)''')
p.write_text(s)
