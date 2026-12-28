from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("progression",('"wizard","shooter","water"','"clock","blast","tree"'),('"Hourglass" in a.items','"Hourglass" in a.get("items",[])'))
change("hud",('const Guide=', 'const Build=preload("res://build_hud.gd")\nconst Guide='),('Tab   Groups','T   Groups'),('Tab cycles','T cycles'),('96,31,"T"', '96,31,"Tab"'),('Roster   ·   T"','Roster   ·   Tab"'),('"L","T"','"L","Tab"'),('"M","T"','"M","Tab"'),('"T    Close"','"Tab    Close"'),('  for i in 3:\n   if offer_box','  if Rect2(18,78,259,39).has_point(p):\n   game.build_open=true\n   return true\n  for i in 3:\n   if offer_box'),(' label(69,105,"Tonics" if tonics else "%d / 4"%a.items.size(),15,FAINT,bold)',' label(69,105,"K   Build" if Roster.click_hero(a.role) else "%d / 4"%a.items.size(),15,GOLD,bold)'),(' if a.points>0:\n  frame(18,270','''   elif item<0 and a.items[i] in Build.P.GEAR:
    glyph(Build.P.GLYPHS[Build.P.GEAR.find(a.items[i])],x+28,232,TEAMS[0])
 if a.points>0:
  frame(18,270'''),(' label(147,293,"+%d"%a.points',' label(147,293,"+%d    K   Skills"%a.points'),(' draw_overlays(sim,a,objective)',''' Build.feedback(self,a)
 draw_overlays(sim,a,objective)
 if game.build_open:
  Build.draw(self,a)
  return'''),('else Loadouts.cooldown(r,race,j)','else Build.P.cooldown(a,j,Loadouts.cooldown(r,race,j))'),('  if hovered(card):\n   var help','  for point in Build.P.rank(a,j): diamond(card.position.x+8+point*10,card.end.y-5,3,GOLD)\n  if hovered(card):\n   var help'),('·   %ss cooldown','·   %.1fs cooldown'))
change('hud_canvas',('key,15,c,bold,true','key,11 if key=="Tab" else 15,c,bold,true'))
change('world',('b.k in sim.BASES+["wall"]','(b.k in sim.BASES or b.k=="wall")'))
