from pathlib import Path
s=Path('.tmp/army/match.base').read_text().replace('  else: d*=ARMY_PRESSURE','''  else: d*=army_pressure(a,b)
 elif a.id<Roster.SIZE and a.role!=Roster.KING and veteran(b):
  d*=Cmd.Invest.HERO_DAMAGE''')
s=s.replace('func hurt(a,b,d,area_risk=false,reflected=false):','''func veteran(unit):
 return unit.t in [0,1] and unit.k in ["cavalry","siege"] and unit.job!=-2 and unit.life<0 and not unit.has("summoner") and Cmd.Invest.ENGINES in crowns[unit.t].fort.picks

# Ordinary troops lose their bonus against experienced heroes gradually.
# Trained heavy units retain full pressure after Siege works.
func army_pressure(unit,hero):
 if unit.k not in Production.TROOPS or unit.job==-2 or veteran(unit): return ARMY_PRESSURE
 var experience=clampf(inverse_lerp(15.,float(MAX_LEVEL),float(hero.level)),0.,1.)
 return lerpf(ARMY_PRESSURE,1.,experience)

func hurt(a,b,d,area_risk=false,reflected=false):''')
Path('match.gd').write_text(s)
p=Path('investments.gd')
s=p.read_text().replace('const DISCOUNTS=4','const HERO_DAMAGE=.45\nconst DISCOUNTS=4').replace('effect="+25% trained siege damage"','effect="+25% siege dmg · Heavy armor"')
p.write_text(s)
p=Path("army_trial.gd")
s=p.read_text()
s=s[:s.index(' for i in m.MAX_LEVEL-1:')]+''' if role==R.SHOOTER:
  for i in 10: m.equip_bot(a)
  for i in 3: m.command(a.id,m.Cmd.TUNE+2,a.p)
 else:
  m.reward(a,0,100*(m.MAX_LEVEL-1))
  for slot in 4:
   for rank in m.Progress.GATES[slot]: m.command(a.id,m.Cmd.TRAIN_SKILL+slot,a.p)
  for i in a.points: m.command(a.id,m.Cmd.STRENGTH if i%2==0 else m.Cmd.FORTITUDE,a.p)
  for item in m.Cmd.BOT_BUILDS[role]: m.command(a.id,item,a.p)
  for i in m.Cmd.ITEM_LIMIT: m.command(a.id,m.Cmd.FORGE+i,a.p)
'''+s[s.index(' var f=m.crowns'):]
p.write_text(s)
