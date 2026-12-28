from pathlib import Path
p=Path('field_hud.gd');s=p.read_text().replace('h.FleetHUD.bounds(fort).has_point(p)','h.FleetHUD.bounds(fort,h.focused()).has_point(p)').replace('str(a.mana),13','str(floori(a.mana)),13').replace('str(a.gold),15','str(a.gold),12 if a.gold>=10000 else 15').replace('str(bank[i]),13','str(bank[i]),11 if bank[i]>=100000 else 13')
p.write_text(s)
p=Path('fleet_hud.gd');s=p.read_text().replace('static func bounds(f):','''const STRIP=Rect2(16,84,235,36)
const LOCATE=Rect2(16,84,45,36)

static func bounds(f,compact=false):
 if compact: return STRIP if f.age>=2 else Rect2()''').replace('static func button(i):','''static func button(i,compact=false):
 if compact: return Rect2(LOCATE.end.x+38*i,STRIP.position.y,36,36)''')
s=s.replace(' if HEADER.has_point(p)',' var compact=game.hud.focused()\n var locate=LOCATE if compact else HEADER\n if locate.has_point(p)').replace('if not button(i).has_point','if not button(i,compact).has_point')
s=s.replace(' var panel=bounds(f)\n h.frame',' var compact=h.focused()\n var panel=bounds(f,compact)\n if not panel.has_area(): return\n h.frame').replace(' h.glyph("anchor",40',' if not compact: h.glyph("anchor",40')
s=s.replace(' h.label(58,TOP+27,"FLEET",16,h.GOLD,h.bold)\n if ready:', ''' if not compact: h.label(58,TOP+27,"FLEET",16,h.GOLD,h.bold)
 if compact:
  var center=LOCATE.get_center()
  h.glyph("warship",center.x-8,center.y,SEA,.7)
  h.label(center.x+10,center.y+5,str(ships.size()),13,h.IVORY,h.bold,true)
  h.explain(LOCATE,"Locate fleet","Click to cycle ships. %d/%d hulls   ·   %d/%d seats occupied."%[ships.size(),Navy.LIMIT,loaded,seats])
 elif ready:''')
s=s.replace('  var r=button(i)','  var r=button(i,compact)').replace('r.get_center().x,TOP+55','r.get_center().x,r.get_center().y if compact else TOP+55').replace('  h.label(r.get_center().x,TOP+85','  if not compact: h.label(r.get_center().x,TOP+85').replace(' if selected<0 and not ready:', ' if compact: return\n if selected<0 and not ready:')
p.write_text(s)
p=Path('test_map.gd');s=p.read_text().replace('fleet_ui.button(3)','fleet_ui.button(3,g.hud.focused())').replace('fleet_ui.button(i)','fleet_ui.button(i,g.hud.focused())').replace('fleet_ui.HEADER.get_center()','fleet_ui.LOCATE.get_center()').replace(' var fleet_ui=g.hud.FleetHUD',''' var fleet_ui=g.hud.FleetHUD
 check(not g.hud.king_panel_at(fleet_ui.LOCATE.get_center()),"Locked fleet has no invisible hit target")''').replace(' g.sim.crowns[0].fort.age=2\n g.sim.spawn("academy"',''' g.sim.crowns[0].fort.age=2
 check(g.hud.king_panel_at(fleet_ui.LOCATE.get_center()),"Steel unlocks the compact fleet strip")
 check(not g.hud.king_panel_at(fleet_ui.HEADER.get_center()),"Detailed fleet header leaves no hidden hit target")
 g.sim.spawn("academy"''');p.write_text(s)
p=Path('rts_controls.gd');s=p.read_text().replace('  h.label(x,y+25,"   ".join(names).left(20),14,h.GOLD,h.bold)','''  if town or counts.size()>3:
   h.glyph("home" if town else "flag",x+5,y+18,h.GOLD,.85)
   h.label(x+24,y+23,names[0] if town else str(ids.size()),14,h.GOLD,h.bold)
  else:
   var column=x
   for kind in counts:
    h.glyph(kind if h.icons.strokes.has(kind) else "flag",column,y+18,h.GOLD,.78)
    h.label(column+16,y+23,str(counts[kind]),14,h.IVORY,h.bold)
    column+=60''');p.write_text(s)
