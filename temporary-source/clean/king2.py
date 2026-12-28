from pathlib import Path
def read(k): return Path(k+'.gd').read_text()
def save(k,s): Path(k+'.gd').write_text(s)
s=read('game').replace('if (eagle or Roster.click_hero(player_role)) and not hud.atlas.expanded:', 'if (eagle or not Roster.mouse_look(player_role)) and not hud.atlas.expanded:')
s=s.replace('  if player_role==Roster.KING and e.button_index in [4,5]: zoom=clampf(zoom+(3 if e.button_index==5 else -3),16,88)','''  if player_role==Roster.KING and e.button_index in [4,5]:
   # Keep the tile beneath the pointer stationary while zooming on the field.
   var next=clampf(zoom+(3 if e.button_index==5 else -3),16,88)
   focus=sim.clamp_map(focus+(world.point(e.position)-focus)*(1.-next/zoom))
   zoom=next''')
save('game',s)
s=read('rts_controls')
i=s.index(' ids=previous.duplicate()',s.index('func input('));j=s.index('func context',i)
s=s[:i]+''' ids=box_members(g)
 return true

func box_members(g):
 var chosen=previous.duplicate()
 prune_list(g,chosen)
 if chosen.size() and RTS.centre(g.sim.u.get(chosen[0]),g.side): chosen.clear()
 var rect=box()
 for b in g.sim.u.values():
  if chosen.size()>=RTS.LIMIT: break
  if not RTS.controls(b,g.side) or chosen.has(b.id): continue
  if rect.has_point(g.world.cam.unproject_position(g.world.pos(b.p,.65))): chosen.append(b.id)
 return chosen

'''+s[j:]
i=s.index(' var workers=worker(g)',s.index('func context'));j=s.index(' if chosen:',i)
s=s[:i]+''' var chosen=context_target(g,p)
'''+s[j:s.index('func shortcut',j)]+'''func context_target(g,p):
'''+s[i:j]+''' return chosen

'''+s[s.index('func shortcut',j):]
s=s.replace('  h.draw_rect(box(),Color("60f5d3"),false,1.5)','''  h.draw_rect(box(),Color("60f5d3"),false,1.5)
  Display.drag_preview(h,box_members(h.game),end)''')
s=s.replace('  if h.order_box(0).has_point(p): train(g,P.VILLAGER)','  if h.order_box(0).has_point(p): train(g,P.VILLAGER)')
s=s.replace(' if e.keycode==KEY_T: clear()', ' if e.keycode==KEY_T:\n  clear()\n  g.placement=-1')
s=s.replace(' if ids.is_empty(): return false\n if e.keycode==KEY_H:', ' if ids.is_empty(): return false\n if e.keycode in [KEY_H,KEY_G,KEY_E,KEY_Q]: g.placement=-1\n if e.keycode==KEY_H:')
save('rts_controls',s)
s=read('rts_hud').replace(' if b.has("directive"): return -1',' if b.has("directive"): return 4 if b.directive.verb==RTS.HOLD else -1')
s=s.replace(' for kind in members(g).keys():',' var by_type=members(g)\n for kind in by_type:').replace('  for id in ui.ids:\n   var b=g.sim.u[id]\n   if b.k!=kind: continue','  for id in by_type[kind]:\n   var b=g.sim.u[id]')
s=s.replace(' if names.size()>1 or detail.begins_with("Ctrl"): line="Right-click to order"',''' if detail.begins_with("Ctrl"): line="Right-click to order"
 elif ui.ids.size()>1:
  var first=h.game.sim.u[ui.ids[0]]
  for id in ui.ids:
   var b=h.game.sim.u[id]
   if first.get("directive",{}).get("verb",-1)!=b.get("directive",{}).get("verb",-1) or first.job!=b.job:
    line="Mixed orders"
    break''')
s=s.replace('  if g.squad_ui.ids.size(): orders(h,sim,a,cam)','''  if g.squad_ui.ids.size() and not g.squad_ui.drag:
   orders(h,sim,a,cam)
   if h.can_hover and not h.king_panel_at(h.pointer) and not h.atlas.panel.has_point(h.pointer): context_badge(h,sim,a)''')
s=s.replace('  if start.distance_to(end)<24: continue','  if start.distance_to(end)<24: continue')
save('rts_hud',s)
s=read('hud').replace(' if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:', ' if r==3 and not atlas.expanded and game.placement<0 and a.hp>0 and not game.squad_ui.drag:')
s=s.replace('  if not village_bounds().has_point(cursor) and cursor.x>280 and cursor.y<bottom-138 and (not atlas.panel.has_point(cursor) or atlas.bounds.has_point(cursor)):','  if not king_panel_at(cursor) and cursor.y<bottom-138 and not atlas.panel.has_point(cursor):')
s=s.replace(' if focused() and not locked: glyph("plus",row.end.x-6,row.position.y+7,GOLD if enough else FAINT,.44)',''' if focused() and not locked:
  var tint=GOLD if enough else FAINT
  label(row.position.x+5,row.position.y+11,key,10,tint,bold,true)
  box(row.position.x+3,row.end.y-2,row.size.x-6,2,Color(TEAMS[0] if j<Production.ARMORY else GOLD,.66 if enough else .2))''')
s=s.replace(' if j==Production.FARM: wheat(row.get_center(),color,1.1)',' if j==Production.FARM: wheat(row.get_center(),color,.85 if focused() else 1.1)')
s=s.replace(' if locked: glyph("lock",row.end.x-6,row.position.y+7,FAINT,.56)',' if locked: glyph("lock",row.end.x-6,row.position.y+7,FAINT,.56)')
save('hud',s)
s=read('rts').replace(' sim.note(king,"Building %s   ·   %d workers"%[item.kind,workers.size()])',' sim.note(king,"Building %s   ·   %d %s"%[item.kind,workers.size(),"worker" if workers.size()==1 else "workers"])')
save('rts',s)
