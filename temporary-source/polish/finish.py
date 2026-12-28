exec(open('.tmp/polish/update.py').read().split("edit('hud_canvas'")[0])
edit('hud',
 ('draw_rect(rect,accent if selected or hover or primary else Color("456073"),false,1)','draw_rect(rect,accent if selected or hover or primary else Color("456073"),false,1.5)'),
 (' label(x+93,y+14,name,18,IVORY,bold)',' label(x+93,y+14,name,fit(name,title,20,210),IVORY,title)'),
 (' var font_size=16\n while font_size>13 and body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>355: font_size-=1\n label(x+59,y+40,text,font_size,FAINT)',' label(x+59,y+40,text,fit(text,body,16,355),FAINT)'),
 ('var hero=K.SPECIALISTS[race] if role==Roster.KING else Loadouts.TITLES[role][race]','var hero=Loadouts.TITLES[role][race]'),
 ('  label(left+60,top+28,role_names[role]+("  %d"%b.level if level else ""),17,IVORY,bold)','''  label(left+60,top+28,role_names[role],18,IVORY,title)
  if level:
   draw_circle(Vector2(left+45,top+47),11,BASE)
   label(left+45,top+52,str(b.level),14,GOLD,bold,true)'''),
 ('"LAST SEEN"),13,FAINT','"LAST SEEN"),14,FAINT'),
 ('"ROLE",13,FAINT','"ROLE",14,FAINT'),('"PLAYER",13,FAINT','"PLAYER",14,FAINT'),
 (' label(x+32,y+566,"K   Kills      D   Deaths      A   Assists",15,FAINT,bold)',' box(x+24,y+534,1132,1,LINE)\n label(x+32,y+566,"K   Kills      D   Deaths      A   Assists",16,FAINT,bold)'))
edit('build_hud',('ink if hover or ready else h.LINE,false,1.)','ink if hover or ready else h.LINE,false,1.5)'))
edit('hud_art',('h.box(x+1,card.position.y,38,17,h.BASE)','h.box(x+1,card.position.y,38,17,h.BASE)'))
edit('tactical_map',('scale=9./64.','scale=11./64.'),('(.29 if hud.focused()','(.35 if hud.focused()'),('(.6 if hud.focused()','(.72 if hud.focused()'),
 ('elif b.rich: hud.diamond(p.x,p.y,2.5,RESOURCE_COLORS[i])','elif b.rich: hud.diamond(p.x,p.y,3.2,RESOURCE_COLORS[i])'),('else: disc(p,1.6,RESOURCE_COLORS[i])','else: disc(p,1.9,RESOURCE_COLORS[i])'),
 (' hud.draw_texture_rect(terrain,bounds,false)',' hud.draw_texture_rect(terrain,bounds,false)\n hud.draw_rect(bounds,Color(hud.BRASS,.52),false,1.5)'))
edit('lobby_hud',('   h.box(left,top,376,48,Color(c,.15) if taken else h.BASE)','''   var seat=Rect2(left,top,376,48)
   h.gradient(seat,c.darkened(.76) if taken else h.PANEL,h.BASE,true)
   h.draw_rect(seat,Color(c,.55) if taken else h.LINE,false,1.5)'''),
 ('   h.label(left+320,top+30','   h.label(left+316,top+30'),
 ('   h.label(left+303,top+34,info,16,h.GOLD if m.recommended==slot else h.FAINT,h.bold,true)','''   var recommended=free and m.recommended==slot
   if recommended: h.box(left+254,top+13,92,30,Color(h.GOLD,.13))
   h.label(left+300,top+34,info,16,h.GOLD if recommended else h.FAINT,h.bold,true)'''))
edit('hud_canvas',('draw_rect(rect,Color("476071"),false,1)','draw_rect(rect,Color("476071"),false,1.5)'),('draw_rect(rect,Color("587383"),false,1)','draw_rect(rect,Color("587383"),false,1.5)'))
