from pathlib import Path
p=Path('commands.gd')
s=Path('.tmp/fights/commands.gd').read_text().replace('const ITEM_LIMIT=4','''const ITEM_LIMIT=4
const FORTITUDE_HP=260
const LEVEL_HP=200

static func vitality_hp(items) -> int:
 return 320 if "Vitality" in items else 550
''')
a=s.index('static func vitality_hp')
b=s.index('const ITEMS')
v=s[a:b]
s=s[:a]+s[b:]
s=s.replace('static func production(',v+'\nstatic func production(')
p.write_text(s)
s=Path('.tmp/fights/base.gd').read_text().replace('":[340,6','":[3950,6').replace('":[175,6','":[3300,6').replace('":[220,5','":[2550,5').replace('":[310,4','":[1800,4')
s=s.replace(' a.cap+=20\n if a.hp>0: a.hp=minf(a.cap,a.hp+30)',' a.cap+=Cmd.LEVEL_HP\n if a.hp>0: a.hp=minf(a.cap,a.hp+Cmd.LEVEL_HP)')
s=s.replace('  a.items.append(Cmd.ITEMS[i-Cmd.POWER])\n','').replace('   var gain=60 if a.items.count("Vitality")==1 else 35','   var gain=Cmd.vitality_hp(a.items)').replace('   a.cap+=gain','   a.cap+=gain\n  a.items.append(Cmd.ITEMS[i-Cmd.POWER])').replace('a.items.count("Power")==1','"Power" not in a.items').replace('   a.cap+=30\n   a.hp+=30','   a.cap+=Cmd.FORTITUDE_HP\n   a.hp+=Cmd.FORTITUDE_HP')
s=s.replace(' if Dragon.protected_unit(self,b):',''' if b.id<Roster.SIZE and a.id>=Roster.SIZE and not a.has("summoner"):
  if a.t==2: d*=8.
  elif a.k in BASES or a.has("royal"): d*=6.
  else: d*=3.
 if Dragon.protected_unit(self,b):''')
s=s.replace('  interrupt(b)\n  if a.id','  b.recover_at=clock+7.\n  interrupt(b)\n  if a.id').replace(' a.hp=minf(a.cap,a.hp+dt*(10 if a.p.distance_to(a.home)<9 else 1.2))',''' if clock>=a.get("recover_at",0.):
  var rate=.06 if a.p.distance_to(a.home)<9 else .018
  a.hp=minf(a.cap,a.hp+dt*rate*a.cap)''')
Path('match.gd').write_text(s)
