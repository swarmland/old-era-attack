from pathlib import Path
def change(file,a,b):
 p=Path(file+'.gd')
 s=p.read_text()
 assert s.count(a)==1
 p.write_text(s.replace(a,b))
change('hud',' if focused(): return Rect2(size.x*.5-192,court().position.y-42,384,36)',''' if focused(): return Field.Command.order_tray(self)''')
change('hud',' if focused(): return Rect2(army_bounds().position+Vector2(194+i*38,1),Vector2(36,34))',' if focused(): return Field.Command.order_button(self,i)')
change('rts_hud','static func summary_box(h):\n return Rect2(h.army_bounds().position,Vector2(190,36))','''# The selection tray shares the width of the city and training dock.
# Keep the compact group picker when no unit is selected.
static func order_tray(h):
 var extent=Vector2(616,62) if h.game.squad_ui.ids.size() else Vector2(384,36)
 return Rect2(Vector2(h.size.x*.5-extent.x*.5,h.court().position.y-extent.y-6),extent)

static func order_button(h,i):
 var tray=order_tray(h)
 if h.game.squad_ui.ids.is_empty():
  return Rect2(tray.position+Vector2(194+i*38,1),Vector2(36,34))
 return Rect2(tray.position+Vector2(207+i*81,4),Vector2(79,54))

static func summary_box(h):
 var tray=order_tray(h)
 return Rect2(tray.position,Vector2(204,tray.size.y))''')
change('rts_hud',''' h.label(p.x+10,p.y+15,title,13,h.GOLD,h.bold)
 h.label(p.x+10,p.y+30,line.left(28),12,h.IVORY,h.bold)
 h.glyph("expand",r.end.x-16,p.y+17,SEA,.6)''',''' var combat=line=="March · In combat"
 var tint=Color("ffb16b") if combat else SEA
 h.gradient(r.grow(-4),Color(tint,.13),Color(tint,0.),true)
 h.box(p.x+4,p.y+6,3,r.size.y-12,tint)
 h.label(p.x+16,p.y+25,title,h.fit(title,h.bold,19,152),h.IVORY,h.bold)
 h.draw_string(h.bold,p+Vector2(16,48),line,HORIZONTAL_ALIGNMENT_LEFT,180,h.fit(line,h.bold,17,180),tint)
 h.glyph("expand",r.end.x-17,p.y+20,h.GOLD,.72)''')
change('rts_controls','''  h.draw_rect(r,Color(h.GOLD,.15 if h.hovered(r) else .05))
  h.draw_rect(r,h.GOLD if h.hovered(r) else h.LINE,false)
  if h.focused():''','''  if h.focused():''')
change('rts_controls','''   h.Field.order(h,r,labels[i],h.GOLD if h.hovered(r) or active else h.IVORY)
   if active: h.draw_rect(r,h.GOLD,false,2.)''','''   var tint=h.GOLD if h.hovered(r) or active else h.IVORY
   h.finish.face(h,r,h.hovered(r),active)
   var icon=Rect2(r.position+Vector2(0,2),Vector2(r.size.x,27))
   h.Field.order(h,icon,labels[i],h.GOLD)
   h.label(r.get_center().x,r.end.y-6,labels[i],16,tint,h.bold,true)''')
change('rts_controls','   h.label(r.get_center().x,r.position.y+19,labels[i],14,h.IVORY,h.bold,true)','''   h.draw_rect(r,Color(h.GOLD,.15 if h.hovered(r) else .05))
   h.draw_rect(r,h.GOLD if h.hovered(r) else h.LINE,false)
   h.label(r.get_center().x,r.position.y+19,labels[i],14,h.IVORY,h.bold,true)''')
