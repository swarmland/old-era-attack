from pathlib import Path
def edit(file,*pairs):
 p=Path(file)
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('hud_art.gd',('var relics:Array','''# Four rows per sheet, addressed by subject rather than network action.
var paintings=[sheet("res://ui/valor.webp"),sheet("res://ui/realm.webp"),sheet("res://ui/guild.webp")]
const ABILITIES={18:0,21:1,2:2,0:3,26:4,24:5,17:6,27:7,8:16,9:17,10:18,11:19,32:20,33:21,34:22,35:23}
const TROOPS={"villager":24,"soldier":25,"archer":26,"cavalry":27,"siege":28,"tower":29,"farm":30,"warship":31,
 "scout":36,"armory":37,"stable":38,"academy":39,"rampart":40,"settle":41,"guard":42,"transport":43}
const COIN=14
const ANVIL=15
const ROLE=44

var relics:Array'''),
(' if symbols.paint(h,rect,id,tint): return',''' if ABILITIES.has(id):
  painting(h,rect,ABILITIES[id],tint)
  return
 if id in [7,28,29] and symbols.paint(h,rect,id,tint): return'''),
('func portrait(h,center', '''func painting(h,r,id,tint=Color.WHITE):
 var page=paintings[id/16]
 h.draw_texture_rect_region(page,r,cell(page,id%16/4,id%4),tint)

func badge(h,p,id,width,edge,tint=Color.WHITE):
 var r=Rect2(p-Vector2.ONE*width*.5,Vector2.ONE*width)
 h.draw_rect(r.grow(2),Color("05090e"))
 painting(h,r,id,tint)
 h.draw_rect(r,edge,false,1.)

func item_icon(h,r,i,tint=Color.WHITE):
 if i<3: h.draw_texture_rect(relics[i],r,false,tint)
 else: painting(h,r,i+5,tint)

func portrait(h,center'''),
('if not symbols.paint(h,card,44+j,shade): h.draw_texture_rect','h.draw_texture_rect'),
('if not symbols.paint(h,icon_box,44+slot,Color.WHITE): h.draw_texture_rect','h.draw_texture_rect'))
edit('hud.gd',(' if j==Production.FARM: wheat(center,color,1.1)\n else: glyph(item.kind,center.x,center.y,color,1. if focused() else 1.13)',''' art.badge(self,center,art.TROOPS[item.kind],32 if focused() else 36,GOLD if hot else LINE,Color("8493a3") if locked else Color.WHITE)'''),
('    glyph(Build.P.GLYPHS[Build.P.GEAR.find(a.items[i])],x+28,232,TEAMS[0])','    art.item_icon(self,Rect2(x+13,217,30,30),3+Build.P.GEAR.find(a.items[i]))'))
edit('king_tools.gd',('  h.glyph(icon,r.get_center().x,r.position.y+20,h.GOLD,.96)','''  var center=Vector2(r.get_center().x,r.position.y+20)
  if icon=="check": h.glyph(icon,center.x,center.y,h.TEAMS[0])
  else: h.art.badge(h,center,h.art.TROOPS[icon],32,h.BRASS)'''))
edit('fleet_hud.gd',('  h.glyph("check" if i==0','''  if i in [1,2]:
   var pos=Vector2(r.get_center().x,r.get_center().y if compact else TOP+55)
   h.art.badge(h,pos,h.art.TROOPS[ICONS[i]],26,SEA if active else h.LINE,Color.WHITE if reason=="" else DIM)
  else: h.glyph("check" if i==0'''))
edit('welcome.gd',(' h.box(530,0,2,h.size.y,h.BRASS)',' h.finish.wash(h,Rect2(0,0,532,h.size.y))\n h.box(530,0,2,h.size.y,h.BRASS)'),
('  h.role_icon(Vector2(79,top+33),j,h.GOLD if selected else h.FAINT)','  h.art.badge(h,Vector2(79,top+33),h.art.ROLE+j,48,h.GOLD if selected else h.LINE)'))
edit('shooter_hud.gd',('const Icons=preload("res://armor_icons.gd")\n',''),
(' h.gradient(rect,Color("37404a") if selected else (Color("274254") if hover else h.PANEL),h.BASE)\n h.draw_rect(rect,tone,false,2 if selected else 1)',' h.finish.face(h,rect,hover,selected,h.GOLD)'),
(' h.gradient(rect,h.PANEL,h.BASE)\n var equipped=cost<0\n var edge=h.TEAMS[0] if equipped else h.LINE\n h.draw_rect(rect,h.GOLD if hover and ready else edge,false)',' var equipped=cost<0\n h.finish.face(h,rect,hover, equipped,h.TEAMS[0] if equipped else h.GOLD)'),
(' Icons.draw(h,Vector2(x+31,y+34 if j==0 else y+43),j)',' h.art.badge(h,Vector2(x+31,y+34 if j==0 else y+43),8 if j==0 else 31+j,44,h.BRASS if ready else h.LINE)'),
(' h.box(x+1,y+1,SIZE.x-2,SIZE.y-2,h.BASE)',' h.gradient(Rect2(x+8,y+8,SIZE.x-16,56),Color("b9893825"),Color("85552500"),true)'),
(' h.glyph("bag",x+42,y+34,h.GOLD,1.15)',' h.art.badge(h,Vector2(x+42,y+34),h.art.ANVIL,36,h.BRASS)'),
(' h.atlas.resource(Vector2(x+890,y+34),0,1.15)',' h.art.painting(h,Rect2(x+878,y+22,24,24),h.art.COIN)'))
