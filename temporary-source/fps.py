from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("commands",("FORGE=71,","""FORGE=71,
 SELECT=75, BUY_GUN=84, SUPPLY=93, TUNE=102, SWIFT_ARMOR=111, PRONE=112,"""),(" if action>=EQUIP and"," if action>=SELECT and action<=PRONE: return role==Roster.SHOOTER\n if action>=EQUIP and"))
change("replication",("VERSION=21","VERSION=22"))
p=Path("shooter.gd")
s=p.read_text().replace(' reset_kit(a)',' Gear.setup(a)\n reset_kit(a)',1)
p.write_text(s[:s.index('const NAMES=')])
