from pathlib import Path
def read(p):return Path(p+'.gd').read_text()
def save(p,s):Path(p+'.gd').write_text(s)
def wrap(s,start,end,condition):
 i=s.index(start);j=s.index(end,i)
 return s[:i]+condition+'\n'+''.join(' '+x for x in s[i:j].splitlines(True))+s[j:]
s=read('hud_art').replace('func icon(h','var symbols=preload("res://ability_symbols.gd").new()\n\nfunc icon(h').replace(' var texture=skills',' if symbols.paint(h,rect,id,tint): return\n var texture=skills')
s=s.replace('  h.draw_texture_rect(spells[j],card,false,Color.WHITE if ready else Color("6a7382"))','  var shade=Color.WHITE if ready else Color("6a7382")\n  if not symbols.paint(h,card,44+j,shade): h.draw_texture_rect(spells[j],card,false,shade)').replace('if shifted: h.draw_texture_rect(spells[slot],icon_box,false)','if shifted:\n  if not symbols.paint(h,icon_box,44+slot,Color.WHITE): h.draw_texture_rect(spells[slot],icon_box,false)')
s=s.replace(' if wizard:\n  h.box',' if wizard and not h.focused():\n  h.box').replace('h.draw_arc(p,30,','h.draw_arc(p,card.size.x*.37,').replace('p.y+8,"%.1f"%remaining,21','p.y+5,"%.1f"%remaining,16 if h.focused() else 21').replace('x+41,card.end.y-23,38,22','card.end.x-29,card.end.y-20,28,19').replace('x+65,card.end.y-7,str(cost)','card.end.x-15,card.end.y-5,str(cost if shifted else h.Z.cost(a,j))').replace(' h.draw_rect(key,h.BASE)',' if h.focused(): key=Rect2(x-2,card.end.y-15,17,17)\n h.draw_rect(key,h.BASE)').replace('key.end.y-6,h.KEYS[j],16','key.end.y-4,h.KEYS[j],12 if h.focused() else 16')
save('hud_art',s)
s=read('tactical_map').replace(' scale=186./EXTENT.y',''' if hud.focused() and not expanded:
  scale=118./EXTENT.y
  bounds=Rect2(Vector2(s.x-18-EXTENT.x*scale,18),EXTENT*scale)
  panel=bounds.grow(3)
  return
 scale=186./EXTENT.y''').replace('if expanded else .43','if expanded else (.29 if hud.focused() else .43)').replace('s if expanded else .88','s if expanded else (.6 if hud.focused() else .88)')
s=wrap(s,' if expanded: hud.label(x+24',' hud.draw_texture_rect(terrain',' if expanded or not hud.focused():')
s=wrap(s,' var north=bounds',' if expanded:\n  var f=',' if expanded or not hud.focused():')
save('tactical_map',s)
save('rescue_hud',read('rescue_hud').replace('if carried or a.p.distance_to(home)<15:', 'if carried or (a.p.distance_to(home)<15 and (not h.focused() or nearby or h.game.comms.inspecting)):'))
save('game',read('game').replace('and hud.SHORTCUTS.has_point(e.position):','and not hud.focused() and hud.SHORTCUTS.has_point(e.position):'))
s=read('hud').replace('var compact=false','const Field=preload("res://field_hud.gd")\nvar compact=true').replace('return game.me>=0 and compact','return game.me>=0 and compact and not game.tutorial')
for name,ret in dict(action_bounds='Rect2(size.x*.5-207,size.y-71,414,56)',layout_button='Field.LAYOUT',court='Rect2(size.x*.5-450,size.y-55,44,40)',army_bounds='Rect2(court().end.x+6,court().position.y,384,40)',city_bounds='Rect2(army_bounds().end.x+6,court().position.y,460,40)',squad_box='Rect2(army_bounds().position+Vector2(38+i*38,1),Vector2(36,38))',order_box='Rect2(army_bounds().position+Vector2(194+i*38,1),Vector2(36,38))',production_row='Rect2(city_bounds().position+Vector2(3+38*index,1),Vector2(36,38))',village_bounds='Field.VILLAGE',village_action='Rect2(Field.VILLAGE.position+Vector2(index*90,0),Vector2(90,30))',skill_box='Rect2(size.x*.5-8+index*54,size.y-67,48,48)').items():
 i=s.index(' return ',s.index('func '+name+'('))
 s=s[:i]+' if focused(): return '+ret+'\n'+s[i:]
s=s.replace(' return ECONOMY.has_point',' if focused(): return Field.panel_at(self,p,fort)\n return ECONOMY.has_point')
s=s.replace('and not focused() and not game.tutorial:', 'and not game.tutorial:').replace(' if SHORTCUTS.has_point(p): return true',' if focused():\n  if Field.click(self,p,role): return true\n  if role!=Roster.KING: return false\n elif SHORTCUTS.has_point(p): return true')
for before,after in [('  if focused():\n   if not Rect2','  if Rect2(18,78'),('  if focused():\n   frame(18','  if a.role==Roster.SHOOTER: ShooterHUD.summary')]:
 i=s.index(before);s=s[:i]+s[s.index(after,i):]
s=s.replace('if role==3 and FleetHUD.bounds(game.sim.crowns[game.sim.u[game.me].t].fort).has_point(p):','if role==3 and Field.fleet_at(self,p,game.sim.crowns[game.sim.u[game.me].t].fort):')
s=s.replace(' BattleHUD.score(self,sim,a)\n sidebar(a,sim)',' if focused(): Field.header(self,sim,a)\n else:\n  BattleHUD.score(self,sim,a)\n  sidebar(a,sim)').replace('or at_den or f.alarm','or f.ready or at_den or f.alarm').replace(' var y=village_bounds().end.y+10 if a.role==3 else 264',' var y=atlas.panel.end.y+10 if focused() else (village_bounds().end.y+10 if a.role==3 else 264)')
s=s.replace(' if a.role==Roster.SHOOTER: return ShooterHUD.belt',' if focused(): return Field.belt(self,sim,a)\n if a.role==Roster.SHOOTER: return ShooterHUD.belt')
i=s.index(' for j in 4:\n  var card=skill_box');j=s.index(' var baseline=bottom-27',i)
part=s[i:j].replace('card.position.x+8+point*10,card.end.y-5,3','card.position.x+8+point*7,card.position.y+2,2.5')
s=s[:i]+' draw_skills(sim,a,r,race)\n'+s[j:]
s=s.replace('func draw_overlays','func draw_skills(sim,a,r,race):\n'+part+'\nfunc draw_overlays')
s=s.replace(' label(row.position.x+6,row.position.y+15,key',' if not focused(): label(row.position.x+6,row.position.y+15,key').replace('row.get_center()+Vector2(3,2)','row.get_center()').replace('row.get_center().x+3,row.get_center().y+2,color,1.13','row.get_center().x,row.get_center().y,color,.9 if focused() else 1.13').replace('row.end.x-11,row.position.y+12','row.end.x-6,row.position.y+7')
save('hud',s)
