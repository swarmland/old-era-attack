from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('snapshot',('static func valid_units','''static func valid_progress(hero):
 if hero.has("ranks"):
  if not hero.ranks is Array or hero.ranks.size()!=4: return false
  for i in 4:
   var rank=hero.ranks[i]
   if not rank is int or rank<0 or rank>(3 if i==3 else 4): return false
  if not hero.get("forged") is int or hero.forged<0 or hero.forged>15: return false
 if hero.has("receipt"):
  var r=hero.receipt
  if not r is Dictionary or not number(r.get("at")) or not r.get("hero") is bool or not r.get("assist") is bool: return false
  for key in ["gold","xp","count"]:
   if not r.get(key) is int or r[key]<0: return false
 return true

static func valid_units'''),('  if hero.has("spell")','  if not valid_progress(hero): return false\n  if hero.has("spell")'))
change('tactical_map',('"Click to move"','"Click   Inspect    ·    Right-click   Move"'))
change('match',(' elif a.k=="king": banks[a.t][0]+=gold',''' elif a.k=="king":
  banks[a.t][0]+=gold
  Progress.receipt(self,a,b,gold+(4 if temporary else 8),0)'''),('   note(u[id],"Assist   +20 city gold")','   Progress.receipt(self,u[id],b,20,0,true)'),('   note(u[id],"Assist   +20 gold")\n',''))
change('build_hud',('  h.label(mid,y+26,title+"     +%d gold"%r.gold+xp,17,h.GOLD,h.bold,true)','''  var currency="city gold" if a.role==h.Roster.KING else "gold"
  h.label(mid,y+26,title+"     +%d %s"%[r.gold,currency]+xp,17,h.GOLD,h.bold,true)'''),('  var forged=a.forged &','  var forged=a.get("forged",0) &'),('return i-15<a.items.size() and not a.forged &','return i-15<a.items.size() and not a.get("forged",0) &'))
change('team_view',(' if b.role==Roster.KING: unit.alive',' if seen and Roster.click_hero(b.role): unit.level=b.level\n if b.role==Roster.KING: unit.alive'))
change('hud',('  label(left+60,top+28,role_names[role],18,IVORY,bold)','''  var level=Roster.click_hero(role) and b.has("level") and (friendly or game.world.in_sight(b.p))
  label(left+60,top+28,role_names[role]+("  %d"%b.level if level else ""),17,IVORY,bold)'''))
