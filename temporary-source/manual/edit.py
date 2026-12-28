from pathlib import Path
import re
def edit(name,*pairs):
 p=Path(name+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
def section(name,a,b,replacement=''):
 p=Path(name+'.gd')
 s=p.read_text()
 i=s.index(a)
 p.write_text(s[:i]+replacement+s[s.index(b,i):])
edit('stronghold',('const WAVE=90.\n',''),('next_engine=0.,',''))
section('stronghold','static func supply_factor','# Each engine')
section('stronghold',' if f.held>0 and sim.clock>=f.next_engine','\nstatic func plan')
section('hud','  if r==3:\n   title_text="Royal siege"',' var at_den=', '''  if r==Roster.KING and sim.Fort.living(sim,foe.gate):
   var step=city.siege_step(sim,a.t)
   goal_text=step.label+"   ·   6" if step.index==Production.SIEGE else step.label+"   ·   F2"
''')
section('city_report','  tip="Hold a rich site',' var row=action(h)', '''  tip=P.prerequisite_error(sim,a.t,P.SIEGE)
  if tip=="": tip=P.price(sim,P.SIEGE)+"   ·   1 population"
''')
edit('city_report',('  if kind=="siege": help+=" Royal siege travels automatically and is excluded."\n',''))
edit('hud',(' and b.job!=-2',''),('(b.job==-2 or sim.Fort.bonus_percent(b,sim.clock)>0)','sim.Fort.bonus_percent(b,sim.clock)>0'),('   var tag="Royal siege   ·   %d"%ceili(b.hp)\n   if bonus: tag=', '   var tag='),('   if bonus: bar(q.x-78','   bar(q.x-78'))
edit('tactical_map',(' and (b.job==-2 or sim.Fort.bonus_percent(b,sim.clock)>0)',''),('   var name="Royal siege" if b.job==-2 else "Siege"\n   tag(p,name+', '   tag(p,"Siege"+'),(' and b.job!=-2',''))
edit('bots',('if b.job!=-2 or b.k!="siege"','if b.k!="siege"'),('meet a fresh wave','meet a new engine'))
edit('match',('2.75 if b.job==-2 else 1.97','1.97'),('return unit.job!=-2 and unit.life','return unit.life'),(' or unit.job==-2',''),('(5 if a.job==-2 else stats[1])','stats[1]'),(' if a.job==-2: plan.destination=Fort.point(1-a.t,Fort.KEEP)\n',''),(' and a.job!=-2',''),('plan.intercepting and b.job==-2','plan.intercepting and b.k=="siege"'))
for name in ['king_hud','population','rts']:edit(name,(' and b.job!=-2' if name!='rts' else ' and a.job!=-2',''))
edit('navy',(' or b.job==-2',''))
edit('kingdoms',('a.job!=-2 and ',''))
edit('investments',('a.job!=-2 and ',''))
edit('investment_panel',(' Royal engines are excluded.',''))
edit('world',('   if b.job==-2: node.scale*=1.4\n',''))
edit('team_view',('job=-2 if b.job==-2 else -1','job=-1'))
edit('masonry',('A royal engine','A siege engine'))
edit('test_stronghold',('f.ready and f.next_engine==0','f.ready'),('m.serial==count and m.u[count-1].job==-2,"A supplied city fields one royal engine per wave"','m.serial==count and not m.has(0,"siege"),"Finishing both buildings never recruits siege"'),(' engine.job=-2\n',''),('engine.p.distance_to(F.point(enemy,F.KEEP))<engine.home.distance_to(F.point(enemy,F.KEEP)),"Royal siege keeps marching during army recall on side "','m.plan_turn(engine,false,false).guarding,"Recruited siege obeys army recall on side "'),('Royal engine builds','Siege builds'))
section('test_stronghold',' f.opened=0.\n m.spawn("armory"',' for level in [1,2,5,9,10]:',''' m.humans[3]=true
 m.spawn("armory",0,F.point(0,82,-18))
 m.spawn("academy",0,F.point(0,86,14))
 var site=m.u.values().filter(func(b):return b.get("rich",false))[0]
 var start=m.serial
 for time in [0.,90.,180.,270.,4000.]:
  m.clock=time
  if time!=180.: F.harvest(m,{t=0},site,12)
  F.develop(m,0)
  check(f.held==int(time!=180.) and m.serial==start,"No siege from claims or elapsed time at %ds"%time)
 m.clock+=F.LEASE+1.
 F.develop(m,0)
 m.banks[0]=[80,0,20,0]
 m.crowns[0].town.food=10
 var residents=m.Pop.census(m,0)
 var order=m.Cmd.production(m.Production.SIEGE)
 check(f.held==0 and m.command(3,order,Vector2.ZERO),"Manual siege remains available without a live claim")
 check(m.serial==start+1 and m.RTS.controls(m.u[start],0) and m.Pop.census(m,0)==residents+1,"One order adds one controllable siege unit")
 check(m.banks[0]==[0,0,0,0] and m.crowns[0].town.food==0 and not m.command(3,order,Vector2.ZERO),"Each siege order requires full payment")
 F.harvest(m,{t=0},site,12)
 m.clock+=90.
 F.develop(m,0)
 check(m.serial==start+1,"Training once never starts recurring deployment")
''')
edit('test_meta',(' var rear=m.spawn',' m.spawn'),(' rear.job=-2\n',''),(' lead.job=-2\n',''),(' threat.job=-2\n',''),(' threat.job=-1\n read.observe(m,t)\n check(not read.threatened,"Ordinary siege cannot bait the royal response")\n',''),('a royal wave','trained siege'))
edit('test_king',(' var royal=m.spawn("siege",1,Vector2.ZERO)\n royal.job=-2\n check(m.troop_stats(royal)[3]==m.STATS.siege[3],"Royal siege unaffected")',' var engine=m.spawn("siege",1,Vector2.ZERO)\n check(is_equal_approx(m.troop_stats(engine)[3],m.STATS.siege[3]*1.3),"Dwarf siege gains the Breaker bonus")'))
edit('test_recording',(' cart.job=-2\n',''))
edit('test_archipelago',(' var royal=m.spawn("siege",t,dock)\n royal.job=-2\n',''),(' and m.u.has(royal.id)',''),('Royal wave stays ashore','Archer stays ashore'))
edit('test_investments',(' siege.job=-2\n check(I.attack(f,siege)==1.,"Automatic engines excluded")\n',''),(' var royal=m.spawn("siege",1,p)\n royal.job=-2\n',''),('rider,engine,royal,foot','rider,engine,foot'),('Heavy troops and royal engines','Heavy troops'))
