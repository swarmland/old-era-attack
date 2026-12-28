from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('arsenal',('const DETECT=','const ARMOR_HP=[500,1000,1500]\nconst POWER=[0,18,52,102]\nconst DETECT='),('  a.boots+=1\n  a.hp+=1000\n  a.cap+=1000','  a.hp+=ARMOR_HP[a.boots]\n  a.cap+=ARMOR_HP[a.boots]\n  a.boots+=1'),('return 1.+.34*a.tuning[i]','return 1.+.01*POWER[a.tuning[i]]'))
change('shooter_hud',(' return [cmd,cost,"MAX" if cost<0 else ("+6% speed" if i==9 else "+18%")]',''' if cost<0: return [cmd,cost,"MAX"]
 if i==9: return [cmd,cost,"+%d HP"%A.ARMOR_HP[a.boots]]
 var rank=a.tuning[i]
 return [cmd,cost,"+%d%%"%(A.POWER[rank+1]-A.POWER[rank])]'''),('"Swift armor  %d/3"%a.boots','"Armor  +6% speed" if a.boots<3 else "Armor  +18% speed"') )
change('shooter_hud',('var title="Armor  +6% speed" if a.boots<3 else "Armor  +18% speed" if i==9 else','var title=("Armor  +6% speed" if a.boots<3 else "Armor  +18% speed") if i==9 else'),('   if i<9 and j==2 and A.DAMAGE[i]>0:', '''   if i==9 and j==0:
    for k in 3: h.box(center.x-44+30*k,center.y+24,26,3,h.TEAMS[0] if k<a.boots else h.LINE)
   if i<9 and j==2 and A.DAMAGE[i]>0:'''))
change('fight_times',('lineups=[],levels=[10,10]):','lineups=[],levels=[10,10],budget=400,spacing=2.8,critical_every=0):'),('  a.p=Vector2(-1.4 if a.t==0 else 1.4,','  a.p=Vector2(spacing*(a.t-.5),'),('   a.gold=400','   a.gold=budget'),('   for j in maxi(0,11-level): m.equip_bot(a)','   for j in (10 if budget>400 else maxi(0,11-level)): m.equip_bot(a)'),('   a.aim=Vector3(dir.x,0,dir.y)','''   a.aim=Vector3(dir.x,0,dir.y)
   if critical_every and a.role==1 and a.ammo[0]%critical_every==0:
    a.aim.y=(m.Gear.head_height(target)+.1-m.Shooter.eye(a))/maxf(.1,a.p.distance_to(target.p))
    a.aim=a.aim.normalized()'''),('func _initialize():\n if "matrix"', '''func shooter_curve():
 for role in [0,2]:
  for spacing in [2.8,28.]:
   for critical in [0,4]:
    var wins=0
    var total=0.
    var rounds=0
    for side in 2:
     for race in 3:
      for other in 4:
       var pair=[1,role] if side==0 else [role,1]
       var lineup=[race,other] if side==0 else [other,race]
       var result=fight([pair[0]],[pair[1]],0,true,lineup,[30,30],2400,spacing,critical)
       if result[2]==side: wins+=1
       rounds+=1
       total+=result[1]
    print("SHOOTER vs %s at %.1fm critical interval %d wins %d/%d mean %.2fs"%[Match.ROLES[role],spacing,critical,wins,rounds,total/rounds])

func _initialize():
 if "shooter" in OS.get_cmdline_user_args():
  shooter_curve()
  quit()
  return
 if "matrix"'''))
