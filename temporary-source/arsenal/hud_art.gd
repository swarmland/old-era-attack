extends RefCounted

const Roster=preload("res://roster.gd")
# Base sheets follow Roster order. Variant sheets reserve the last row
# for the four alternate royal/shooter powers and the four shop items.
var portraits=sheet("res://ui/portraits.webp")
var skills=[sheet("res://ui/abilities.webp"),sheet("res://ui/martial.webp"),sheet("res://ui/arcane.webp")]

static func sheet(path:String) -> Texture2D:
 # A clean checkout can run directly with --script before editor import.
 if FileAccess.file_exists(path):
  var img=Image.load_from_file(path)
  img.generate_mipmaps()
  return ImageTexture.create_from_image(img)
 return load(path)

static func cell(texture:Texture2D,row:int,column:int) -> Rect2:
 var side=texture.get_width()/4.
 return Rect2(column*side,row*side,side,side).grow(-3)

static func skill_id(role:int,race:int,slot:int) -> int:
 if race>0:
  match role:
   Roster.WARRIOR: return 16+(race-1)*4+slot
   Roster.WIZARD: return 32+(race-1)*4+slot
   Roster.SHOOTER:
    if slot==3: return 28+race-1
   Roster.KING:
    if slot==3: return 30+race-1
 return role*4+slot

func icon(h,rect,id:int,tint=Color.WHITE):
 var texture=skills[id/16]
 h.draw_texture_rect_region(texture,rect,cell(texture,(id%16)/4,id%4),tint)

func portrait(h,center,radius,role,race,edge,dim=false):
 var source=cell(portraits,role,race)
 var points=PackedVector2Array()
 var uv=PackedVector2Array()
 for i in 40:
  var d=Vector2.from_angle(TAU*i/40.)
  points.append(center+d*radius)
  uv.append((source.get_center()+d*source.size*.5)/portraits.get_size())
 h.draw_circle(center,radius+3,Color("080b10"),true,-1,true)
 h.draw_colored_polygon(points,Color("727585") if dim else Color.WHITE,uv,portraits)
 h.draw_arc(center,radius+.5,0,TAU,48,edge,1.8,true)

func action(h,card,id,j,ready,empowered,hue,a,duration,shifted):
 var remaining=a.cd[j]
 var royal=a.role==Roster.KING and j==3
 var wizard=a.role==Roster.WIZARD
 var x=card.position.x
 var cost=h.K.WATER if royal else h.Z.COST
 var fraction=clampf(1.-remaining/duration,0.,1.)
 var p=card.get_center()
 var edge=h.GOLD if h.hovered(card) or empowered else (h.BRASS if ready else h.LINE)
 h.draw_rect(card.grow(3),Color("060b10"))
 if shifted:
  hue=h.Z.SHIFT_COLOR[j]
  spell_icon(h,card,j,hue if ready else h.FAINT)
 else: icon(h,card,id,Color.WHITE if ready else Color("6a7382"))
 if wizard:
  h.box(x+42,card.position.y,38,17,h.BASE)
  h.label(x+61,card.position.y+13,"Shift",12,h.GOLD if shifted else h.FAINT,h.bold,true)
 h.draw_rect(card,edge,false,2.)
 if remaining>0:
  h.draw_rect(card,Color("02091277"))
  h.draw_arc(p,30,-PI/2,-PI/2+TAU*fraction,48,hue,3.,true)
  h.label(p.x,p.y+8,"%.1f"%remaining,21,h.IVORY,h.bold,true)
 elif royal or not ready:
  h.box(x+41,card.end.y-23,38,22,h.BASE)
  if royal: h.atlas.resource(Vector2(x+50,card.end.y-12),3,.84)
  h.label(x+65,card.end.y-7,str(cost),14,Color("93d8ff") if ready else h.TEAMS[1],h.bold,true)
 if empowered:
  h.draw_rect(card.grow(3),hue,false,2.)
  h.diamond(p.x,card.position.y,6,h.GOLD)
 var key=Rect2(x-3,card.end.y-21,25,24)
 h.draw_rect(key,h.BASE)
 h.draw_rect(key,edge,false,1.)
 h.label(key.get_center().x,key.end.y-6,h.KEYS[j],16,h.IVORY,h.bold,true)

func wizard_tip(h,j,shifted,help):
 var other="Shift + %s   %s"%[h.KEYS[j],h.Z.SHIFT_NAMES[j]]
 if shifted: return "%s   ·   %d MP   ·   Shared cooldown"%[h.Z.SHIFT_HELP[j],h.Z.COST]
 if j==0: help+=" Double healing on other heroes."
 return "%s   ·   %d MP   ·   %s"%[help,h.Z.COST,other]

func spell_icon(h,card,j,tint):
 var p=card.get_center()
 h.gradient(card,tint.darkened(.52),h.BASE)
 h.draw_arc(p,26,0,TAU,40,Color(tint,.5),1.5,true)
 match j:
  0:
   h.draw_line(p+Vector2.LEFT*14,p+Vector2.RIGHT*14,tint,8,true)
   h.draw_line(p+Vector2.UP*14,p+Vector2.DOWN*14,tint,8,true)
  1:
   for i in 6:
    var d=Vector2.UP.rotated(i*TAU/6.)
    h.draw_line(p,p+d*21,tint,3,true)
    for sign in [-1,1]: h.draw_line(p+d*10,p+d*16+d.orthogonal()*6*sign,tint,2,true)
  2:
   for offset in [Vector2(-8,5),Vector2(8,-6)]:
    var c=p+offset
    h.draw_colored_polygon(PackedVector2Array([c+Vector2.UP*12,c+Vector2.RIGHT*6,c+Vector2.DOWN*12,c+Vector2.LEFT*6]),tint)
  3:
   for side in [-1,1]:
    for row in [-1,0,1]:
     var gap=7 if row else 11
     h.draw_rect(Rect2(p+Vector2(side*gap-6,row*10-4),Vector2(12,8)),tint)

func aura_badge(h,sim,a,center):
 if a.hp<=0: return
 var leader=sim.u[Roster.slot(a.t,Roster.WARRIOR)]
 var owner=a.id==leader.id
 if not owner and not h.W.covers(leader,a): return
 var race=leader.lineage
 var color=Roster.COLORS[race]
 var p=center+Vector2(-36,29)
 h.draw_circle(p,16,h.BASE)
 h.draw_arc(p,15,0,TAU,32,color,2,true)
 h.glyph(["flag","heart","soldier","power"][race],p.x,p.y,color,.83)
 var info=h.W.AURA_TEXT[race]
 if owner:
  var count=0
  for ally in sim.u.values():
   if h.W.covers(leader,ally): count+=1
  h.draw_circle(p+Vector2(15,10),11,h.BASE)
  h.label(p.x+15,p.y+15,str(count),13,color,h.bold,true)
  info+="   ·   %d nearby allies"%count
 h.explain(Rect2(p-Vector2(16,16),Vector2(42,37)),h.W.AURA_NAMES[race]+"   ·   8 m",info)
