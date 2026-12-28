from pathlib import Path
def change(name,*pairs):
 p=Path(name+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b,1)
 p.write_text(s)
change('hud',('var compact=true','var tools=preload("res://king_tools.gd").new()\nvar compact=true:\n set(value):\n  compact=value\n  tools.page=tools.CLOSED'),
('if game.me>=0 and game.player_role==Roster.KING: return court().merge(city_bounds())','if game.me>=0 and game.player_role==Roster.KING: return tools.dock(self) if focused() else court().merge(city_bounds())'),
('size.x*.5-450,size.y-51','size.x*.5-264,size.y-51'),
('Rect2(court().end.x+6,court().position.y,384,36)','Rect2(size.x*.5-192,court().position.y-42,384,36)'),
('Rect2(army_bounds().end.x+6,court().position.y,460,36)','tools.tray(self)'),
('Rect2(city_bounds().position+Vector2(3+38*index,1),Vector2(36,34))','tools.tile(self,index)'),
('func production_click(index):','func production_click(index):\n if index>=Production.ARMORY or tools.page!=tools.TRAIN: tools.page=tools.CLOSED'),
('   city.opened=true','   tools.page=tools.CLOSED\n   city.opened=true'),
('  if army_bounds().has_point(p):','  if focused():\n   if tools.click(self,p): return true\n   return king_panel_at(p)\n  if army_bounds().has_point(p):'),
(' if focused() and not locked:\n  var tint',' if focused():\n  label(row.get_center().x,row.end.y-7,Production.display_name(item.kind),13,color,bold,true)\n if focused() and not locked:\n  var tint'),
('row.position.x+5,row.position.y+11,key,10','row.position.x+8,row.position.y+14,key,11'),
(' if j==Production.FARM: wheat(row.get_center(),color,.85 if focused() else 1.1)\n else: glyph(item.kind,row.get_center().x,row.get_center().y,color,.9 if focused() else 1.13)',' var center=row.get_center()\n if focused(): center.y=row.position.y+20\n if j==Production.FARM: wheat(center,color,1.1)\n else: glyph(item.kind,center.x,center.y,color,1. if focused() else 1.13)'))
p=Path('field_hud.gd')
s=p.read_text()
s=s[:s.index(' h.KingHUD.command_panel')]+' h.tools.draw(h,sim,a,totals)\n'+s[s.index(' if f.age>=2: h.FleetHUD'):]
p.write_text(s.replace(' var bank=sim.banks[a.t]\n','').replace('return Command.panel_at(h,p) or','return h.tools.tray(h).has_point(p) or Command.panel_at(h,p) or'))
change('rts_controls',('func draw(h):\n if drag','func draw_drag(h):\n if drag'),('  Display.drag_preview(h,box_members(h.game),end)\n','  Display.drag_preview(h,box_members(h.game),end)\n\nfunc draw(h):\n draw_drag(h)\n'))
change('rts_hud',('h.court().position+Vector2(i*65,-43)','Vector2(h.size.x*.5-426+i*65,h.tools.top(h)-43)'),('h.city_bounds().position+Vector2(10+i*50,-43)','Vector2(h.size.x*.5-30+i*50,h.tools.top(h)-43)'),('if p.y>=h.court().position.y or p.y<h.court().position.y-43','if p.y>=h.tools.top(h) or p.y<h.tools.top(h)-43'),(' if ui.ids.size() and summary_box',' if h.tools.current(h)==h.tools.ORDERS and ui.ids.size() and summary_box'),('var y=h.court().position.y-(88 if h.focused() else 49)','var y=h.tools.top(h)-88 if h.focused() else h.court().position.y-49'))
p=Path('city_report.gd')
s=p.read_text().replace(' return Rect2(256 if h.focused() else 284,84,160,36)',' if h.focused(): return Rect2(h.court().end.x+324,h.court().position.y,160,36)\n return Rect2(284,84,160,36)').replace(' return Rect2(button(h).end.x+5',' if h.focused(): return Rect2()\n return Rect2(button(h).end.x+5').replace(' opened=not opened',' g.hud.tools.page=g.hud.tools.CLOSED\n opened=not opened')
i=s.index(' var wall=wall_button');j=s.index(' var b=button(h)',i)
s=s[:i]+' if not h.focused():\n'+''.join(' '+l for l in s[i:j].splitlines(True))+s[j:]
p.write_text(s)
change('game',(' if open: hud.city.opened=false',' if open:\n  hud.tools.page=hud.tools.CLOSED\n  hud.city.opened=false'),
(' squad_ui.last_worker=-1',' squad_ui.last_worker=-1\n hud.tools.page=hud.tools.CLOSED'),
('  if e.button_index==2 and placement>=0:', '  if e.button_index==2 and hud.tools.page!=hud.tools.CLOSED:\n   hud.tools.page=hud.tools.CLOSED\n   return true\n  if e.button_index==2 and placement>=0:'),
('  if e.button_index==1 and hud.focused() and hud.Field.Command.click(hud,e): return true','  if e.button_index==1 and hud.focused() and hud.Field.Command.click(hud,e):\n   hud.tools.page=hud.tools.CLOSED\n   return true'),
('  if hud.king_panel_at(e.position): return true','  if hud.king_panel_at(e.position): return true\n  hud.tools.page=hud.tools.CLOSED'),
('  elif hud.city.opened: hud.city.opened=false','  elif hud.city.opened: hud.city.opened=false\n  elif hud.tools.page!=hud.tools.CLOSED: hud.tools.page=hud.tools.CLOSED'),
('func king_shortcut(e,atlas):','func king_shortcut(e,atlas):\n if e.keycode in [KEY_R,KEY_Y,KEY_B,KEY_T,KEY_N,KEY_Q,KEY_E,KEY_F,KEY_G,KEY_H] or e.alt_pressed: hud.tools.page=hud.tools.CLOSED'))
