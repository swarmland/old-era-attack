extends RefCounted

const Roster=preload("res://roster.gd")
# Base sheets follow Roster order. Relics and alternate spells share a separate sheet.
var portraits=sheet("res://ui/portraits.webp")
var skills=[sheet("res://ui/abilities.webp"),sheet("res://ui/martial.webp"),sheet("res://ui/arcane.webp")]

var relics:Array[AtlasTexture]=[]
var spells:Array[AtlasTexture]=[]

func _init():
 var atlas=sheet("res://ui/relics.webp")
 for row in 2:
  for column in 4:
   var tile=AtlasTexture.new()
   tile.atlas=atlas
   tile.region=cell(atlas,row,column)
   tile.filter_clip=true
   if row==0: relics.append(tile)
   else: spells.append(tile)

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
  h.draw_texture_rect(spells[j],card,false,Color.WHITE if ready else Color("6a7382"))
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

func guard_arc(h,b,clock,cam,tint):
 var active=b.get("guard_until",0.)>clock
 var success=b.get("counter_until",0.)>clock
 if not active and not success: return
 var points=PackedVector2Array()
 var hue=h.GOLD if success else tint
 var angle=h.W.GUARD_HALF_ANGLE
 for i in 25:
  var dir=b.guard_dir.rotated(lerpf(-angle,angle,i/24.))
  var pos=h.game.world.pos(b.p+dir*1.55,.18)
  if cam.is_position_behind(pos): return
  points.append(cam.unproject_position(pos))
 h.draw_polyline(points,h.INK,6,true)
 h.draw_polyline(points,hue,3,true)
 for i in [0,12,24]:
  h.diamond(points[i].x,points[i].y,6 if i==12 else 4,hue)
 if b.id==h.game.me:
  var center=cam.unproject_position(h.game.world.pos(b.p))
  var rect=Rect2(center.x-53,center.y+64,106,24)
  h.draw_rect(rect,h.BASE)
  h.glyph("soldier",rect.position.x+15,rect.position.y+11,hue,.65)
  h.label(center.x+9,center.y+81,"Q READY" if success and b.cd[0]<=0 else ("BLOCK" if success else "GUARD"),14,hue,h.bold,true)
  if active: h.bar(rect.position.x,rect.end.y,106,3,(b.guard_until-clock)/h.W.GUARD_TIME,hue)

func cleanse_targets(h,sim,a,q):
 var cam=h.game.world.cam
 var tint=h.Z.SHIFT_COLOR[2]
 for b in sim.u.values():
  if not h.Z.cleanse_target(sim,a,b,q): continue
  var pos=h.game.world.pos(b.p,2.6)
  if cam.is_position_behind(pos): continue
  var p=cam.unproject_position(pos)
  h.draw_circle(p,14,h.BASE)
  h.draw_arc(p,13,0,TAU,24,tint,2.,true)
  h.label(p.x,p.y+5,"F",15,tint,h.bold,true)

func decree_preview(h,sim,a,q,cursor):
 var targets=h.K.decree_targets(sim,a,q)
 var cam=h.game.world.cam
 var ready=a.cd[3]<=0 and a.blind<=0 and sim.banks[a.t][3]>=h.K.WATER and not targets.is_empty()
 var tint=Color("76ffbd") if ready else h.TEAMS[1]
 var ring=PackedVector2Array()
 for i in 49:
  var pos=h.game.world.pos(q+Vector2.from_angle(TAU*i/48.)*h.K.RADIUS)
  if cam.is_position_behind(pos): return
  ring.append(cam.unproject_position(pos))
 h.draw_colored_polygon(ring,Color(tint,.075))
 h.draw_polyline(ring,h.INK,4.,true)
 h.draw_polyline(ring,tint,2.,true)
 for b in targets:
  var pos=h.game.world.pos(b.p,2.2)
  if cam.is_position_behind(pos): continue
  var p=cam.unproject_position(pos)
  h.diamond(p.x,p.y,6,h.BASE)
  h.diamond(p.x,p.y,4,tint)
 var x=clampf(cursor.x-62,282,h.size.x-140)
 var y=clampf(cursor.y+24,94,h.size.y-182)
 h.box(x,y,124,32,h.BASE)
 h.keycap(x+5,y+5,"R",tint)
 h.glyph("villager",x+46,y+16,tint,.7)
 h.label(x+64,y+21,str(targets.size()),14,tint,h.bold,true)
 h.atlas.resource(Vector2(x+91,y+16),3,1.)
 h.label(x+108,y+21,str(h.K.WATER),14,h.IVORY,h.bold,true)
