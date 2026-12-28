from pathlib import Path
def change(f,a,b):
 p=Path(f)
 s=p.read_text()
 assert s.count(a)==1,a
 p.write_text(s.replace(a,b))
change('shooter.gd',''' if Gear.stock(a,a.weapon)<=0:
  for i in [0,1,4,7,8,5]:
   if Gear.owned(a,i) and Gear.stock(a,i)>0:
    equip(a,i)
    return
  if not Gear.home(a) and a.recall<=0 and a.return_cd<=0: sim.recall(a)''',''' if not ensure_stock(a) and not Gear.home(a) and a.recall<=0 and a.return_cd<=0: sim.recall(a)

# The duel arena shares equipment decisions but has no base or supply route.
static func ensure_stock(a):
 if Gear.stock(a,a.weapon)>0: return true
 for i in [0,1,4,7,8,5]:
  if Gear.owned(a,i) and Gear.stock(a,i)>0:
   equip(a,i)
   return true
 return false''')
change('fight_times.gd','   if critical_every and a.role==1 and a.ammo[0]%critical_every==0:', '''   if a.role==Roster.SHOOTER: m.Shooter.ensure_stock(a)
   if critical_every and a.role==Roster.SHOOTER and a.ammo[a.weapon]%critical_every==0:''')
change('test_fights.gd',' # Check the distribution', ''' # These two lineages exhaust their starting ammunition before either falls.
 for pair in [[1,2],[2,1]]:
  var duel=Arena.fight([1],[1],0,true,pair)
  check(duel[2]>=0 and duel[1]<Arena.LIMIT,"Shooter duel resolves using backup equipment %s"%[pair])
 # Check the distribution''')
