from pathlib import Path
def sub(file,a,b):
 p=Path(file)
 s=p.read_text()
 assert s.count(a)==1
 p.write_text(s.replace(a,b))
sub('test_fights.gd',' var in_window=0',' var in_window=0\n var shooter_wins=0\n var wizard_wins=0')
sub('test_fights.gd','    total+=1','''    total+=1
    if result[2]==1-side: shooter_wins+=1
    var opening=Arena.fight([2-side],[1+side],0,false,lineups)
    if opening[2]==side: wizard_wins+=1''')
sub('test_fights.gd',' # Give both opponents',''' check(shooter_wins>0 and shooter_wins<total,"Both roles can win geared Warrior vs Shooter duels")
 check(wizard_wins>0 and wizard_wins<total,"Both roles can win opening Wizard vs Shooter duels")
 # Give both opponents''')
sub('test_balance.gd',' for i in 56: m.reward(a,0,50)',''' m.reward(wizard,0,800)
 check(wizard.level==10 and wizard.cap==4750,"Early Wizard durability converges at level ten")
 for i in 56: m.reward(a,0,50)''')
sub('test_balance.gd',' m=Match.new()\n var caster=m.u[2]',''' m=Match.new()
 var shooter=m.u[1]
 shooter.gold=400
 for i in 5: m.equip_bot(shooter)
 check(shooter.tuning[0]==1 and shooter.gold>=m.Gear.COST[0],"Bot can tune with 400 gold and still afford a refill")
 var caster=m.u[2]''')
sub('test_progression.gd',' var sim=Match.new()',''' var rival=Match.new()
 var scorer=rival.u[0]
 var shooter=rival.u[5]
 check(P.kill_xp(scorer,shooter)==50,"Starting Shooter pays base XP")
 shooter.gold=2000
 rival.command(5,Cmd.SWIFT_ARMOR,shooter.p)
 rival.command(5,Cmd.TUNE,shooter.p)
 var value=P.kill_xp(scorer,shooter)
 check(value==98,"Armor and strongest weapon upgrade raise Shooter defeat XP")
 rival.command(5,Cmd.TUNE+4,shooter.p)
 rival.command(5,Cmd.SELECT+4,shooter.p)
 check(shooter.weapon==4 and P.kill_xp(scorer,shooter)==value,"Backup upgrades cannot stack XP")
 rival.command(5,Cmd.TUNE,shooter.p)
 check(P.kill_xp(scorer,shooter)==value+24,"Strongest upgrade counts while unequipped")
 var sim=Match.new()''')
sub('test_vale.gd',' for worker in workers:', ''' var approaches=[]
 for t in 2:
  var island=Vale.Isles.WEST if t==0 else Vale.Isles.NORTH
  var origin=m.Fort.point(t,m.Fort.MUSTER)
  for site in sites:
   if site.k!="water" or not site.rich or Vale.Isles.region(site.p)!=island: continue
   var path=grid.get_id_path(m.navigation.nearest(grid,origin,site.p),m.navigation.nearest(grid,site.p,origin))
   var length=0.
   for i in range(1,path.size()): length+=Vector2(path[i]-path[i-1]).length()*m.navigation.CELL
   approaches.append(length)
 check(approaches.size()==2 and approaches.min()>0 and approaches.max()/approaches.min()<1.05,"Island spring approaches within 5 percent: %s"%[approaches])
 for worker in workers:''')
