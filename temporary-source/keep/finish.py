from pathlib import Path
def edit(f,*items):
 p=Path(f+'.gd')
 s=p.read_text()
 for a,b in items:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('welcome',('var drop=18 if active else (7 if hover else 0)','var drop=18 if active else 0'),(' var hover=rect.has_point(h.pointer)\n',''),(' h.buttons.append([rect,role])',' var hover=rect.has_point(h.pointer)\n h.buttons.append([rect,role])'),('h.finish.surface(h,rail,h.finish.LEATHER)','h.finish.surface(h,rail,h.finish.WALNUT)'),('h.art.badge(h,Vector2(79,top+33),h.art.ROLE+j,48,h.GOLD if selected else h.LINE)','h.art.portrait(h,Vector2(79,top+33),23,j,g.choices[j],h.GOLD if selected else h.LINE)'))
edit('ui_finish',(' surface(h,r,LEATHER)',' surface(h,r,WALNUT)'),('Color("44261952"),Color("090404ad")','Color("391d1199"),Color("0d0504bf")'),('  surface(h,r.grow(-4),DAMASK,.17)','''  surface(h,r.grow(-5),LEATHER,.72)
  if grand:
   var band=Rect2(r.position+Vector2(5,5),Vector2(r.size.x-10,66))
   surface(h,band,DAMASK,.87)
   h.gradient(band,Color("93271544"),Color("190906bd"))
   h.box(band.position.x,band.end.y,band.size.x,1,Color(edge,.45))'''),(' var tint=Color("ac3c204d") if selected else Color("89552c33")',' var tint=Color("cd392456") if selected else Color("7e47232b")'),(' h.box(r.position.x,r.position.y+2,3,r.size.y-4,accent)',''' h.box(r.position.x,r.position.y+2,3,r.size.y-4,accent)
  h.draw_rect(r.grow(-3),Color(accent,.37),false,1.)'''))
edit('hud_canvas',('res://ui/fonts/EBGaramond.ttf','res://ui/fonts/Alegreya.ttf'),('Color("ffd381")','Color("ffda88")'),('Color("ddc9ab")','Color("e0ccb0")'),('Color("c49c60")','Color("cc9e5b")'),('Color("816044")','Color("94704e")'),('Color("54392b"),Color("231511")','Color("603522"),Color("200e09")'),('  gradient(Rect2(x,y,fill,h),c,c.darkened(.22))','  gradient(Rect2(x,y,fill,h),c.lightened(.08),c.darkened(.34))'))
edit('hud',(' gradient(bounds,Color("392219f8"),Color("140905fa"))',' finish.deck(self,bounds)'),(' gradient(row,Color(color,.18 if hot else .075),Color(color,.02),true)\n draw_rect(row,GOLD if hot else LINE,false,1.)',' finish.face(self,row,hovered(row),chosen)'),(' box(x+330,y+2,1,488,LINE)',' box(x+330,y+2,2,488,BRASS)'),('art.badge(self,Vector2(left+22,y+91),art.ROLE+role,42,hue)','art.portrait(self,Vector2(left+22,y+91),21,role,race,hue)'),('Color("030c18b0")','Color("120806bb")'),('Color("030c18c0")','Color("120806c0")'))
edit('field_hud',(' plate(h,score)',' h.finish.deck(h,score)'),(' h.label(mid,35,',' h.finish.surface(h,Rect2(mid-32,15,64,28),h.finish.DAMASK)\n h.label(mid,35,'),(' plate(h,Rect2(r.position,Vector2(193,56)))',''' h.finish.deck(h,r)
 h.finish.surface(h,Rect2(r.position+Vector2(4,4),Vector2(186,48)),h.finish.DAMASK,.75)
 h.box(r.position.x+194,y+5,1,46,h.BRASS)'''),(' h.draw_circle(c+Vector2(15,15),11,h.BASE,true,-1,true)',' h.draw_circle(c+Vector2(15,15),12,h.BRASS,true,-1,true)\n h.draw_circle(c+Vector2(15,15),10,h.BASE,true,-1,true)'),(' plate(h,Rect2(16,y,169,40))',' h.finish.deck(h,Rect2(16,y,169,40))'),(' plate(h,Rect2(x,y,169,40))',' h.finish.deck(h,Rect2(x,y,169,40))'),(' var ammo=str(a.ammo[i]) if bomb else "%d/%d"%[a.ammo[i],a.reserve[i]]\n h.label(x+126,y+26,ammo,h.fit(ammo,h.bold,20,74),h.IVORY if a.ammo[i] else h.TEAMS[1],h.bold,true)',''' var ammo=str(a.ammo[i])
 h.box(x+88,y+7,1,26,h.LINE)
 h.label(x+(128 if bomb else 108),y+27,ammo,h.fit(ammo,h.bold,23,35),h.IVORY if a.ammo[i] else h.TEAMS[1],h.bold,true)
 if not bomb:
  var reserve="/ "+str(a.reserve[i])
  h.label(x+145,y+26,reserve,h.fit(reserve,h.bold,15,37),h.FAINT,h.bold,true)'''),(' plate(h,court)',' h.finish.deck(h,h.tools.dock(h))\n plate(h,court)'))
edit('king_tools',('  h.Field.plate(h,r)\n  if active or h.hovered(r):\n   h.draw_rect(r,Color(h.GOLD,.14 if active else .07))\n   h.box(r.position.x,r.position.y,r.size.x,2,h.GOLD)\n  h.glyph(ICONS[i],r.position.x+21,r.get_center().y,h.GOLD if active else h.Field.LIFE,.81)\n  h.label(r.position.x+41,r.position.y+23,NAMES[i],16,tint,h.bold)','''  h.finish.face(h,r,h.hovered(r),active)
  var art_id=[0,h.art.ROLE,h.art.TROOPS.soldier,h.art.TROOPS.armory][i]
  h.art.badge(h,r.position+Vector2(20,18),26,26,h.BRASS) if false else h.art.badge(h,r.position+Vector2(20,18),art_id,26,h.BRASS)
  h.label(r.position.x+39,r.position.y+24,NAMES[i],17,tint,h.title)'''.replace('h.art.badge(h,r.position+Vector2(20,18),26,26,h.BRASS) if false else ','')),('const ICONS=["","flag","soldier","settle"]\n',''),(' h.Field.plate(h,tray(h))',' h.finish.deck(h,tray(h))'),('  h.draw_rect(r,Color(h.GOLD,.15 if h.hovered(r) else .05))','  h.finish.face(h,r,h.hovered(r))'))
edit('king_hud',('  h.gradient(r,Color(h.GOLD,.24) if selected else Color(h.IVORY,.1 if h.hovered(r) else .045),h.BASE)\n  h.draw_rect(r,h.GOLD if selected else h.LINE,false,1.)','  h.finish.face(h,r,h.hovered(r),selected)'),('  h.draw_rect(r,Color(tint,.13 if hot else .05))\n  h.draw_rect(r,tint if hot else h.LINE,false)','  h.finish.face(h,r,h.hovered(r),h.game.placement==h.order_action(i),tint)'))
edit('shooter_hud',(' h.gradient(Rect2(x-12,y-5,394,89),Color("2d1910e6"),Color("150905f5"))\n h.box(x-12,y-5,394,1,h.BRASS)\n h.gradient(Rect2(18,y-5,306,89),Color("2d1910ea"),Color("150905ef"))\n h.box(18,y-5,306,1,h.BRASS)',' h.finish.deck(h,Rect2(x-12,y-5,394,89))\n h.finish.deck(h,Rect2(18,y-5,306,89))'))
edit('lobby_hud',('Color("030c18','Color("120806'),('  h.gradient(seat,c.darkened(.76) if taken else h.PANEL,h.BASE,true)\n   h.draw_rect(seat,Color(c,.55) if taken else h.LINE,false,1.5)','  h.finish.face(h,seat,false,taken,c)'),('   h.role_icon(Vector2(left+31,top+28),r,c if free else h.FAINT)','   h.art.badge(h,Vector2(left+31,top+28),h.art.ROLE+r,38,c if free else h.LINE,Color.WHITE if free else h.FAINT)'))
edit('battle_hud',('Color("101823")','Color("4b1610")'),('  h.gradient(Rect2(x,0,248,42),Color(tint,.22),Color(tint,0.))','  h.finish.surface(h,Rect2(x,0,248,42),h.finish.WALNUT,.72)\n  h.gradient(Rect2(x,0,248,42),Color(tint,.22),Color(tint,0.))'))
edit('build_hud',(' h.draw_texture_rect(h.finish.book,cover,false)',' h.finish.deck(h,cover.grow(6))\n h.draw_texture_rect(h.finish.book,cover,false)'))
edit('investment_panel',('  h.draw_rect(r,Color(SEA,.16 if marked else (.09 if h.hovered(r) and not locked else .035)))\n  h.draw_rect(r,SEA if marked else h.LINE,false)','  h.finish.face(h,r,h.hovered(r) and not locked,marked,SEA)'))
edit('tactical_map',('Color("03101ebd")','Color("150b06bd")'),('hud.draw_rect(row,Color("285452") if chosen else (hud.LINE if row.has_point(hud.pointer) else hud.INK))','hud.finish.face(hud,row,row.has_point(hud.pointer),chosen)'),('hud.box(x,r.position.y,238,r.size.y,Color("23455a") if selected else hud.PANEL)','hud.finish.face(hud,r,hud.hovered(r),selected)'))
