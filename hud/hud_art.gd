extends RefCounted

const Roster=preload("res://sim/roster.gd")
# Base sheets follow Roster order.
var views=[]
var armory=sheet("res://ui/armory.webp")
var portraits=sheet("res://ui/portraits.webp")
var shared=sheet("res://ui/abilities.webp")

# Four rows per sheet, addressed by subject rather than network action.
var paintings=[sheet("res://ui/valor.webp"),sheet("res://ui/realm.webp"),sheet("res://ui/guild.webp"),sheet("res://ui/tempest.webp")]
const ABILITIES={18:0,21:1,2:2,0:3,26:4,24:5,17:6,27:7,8:16,9:17,10:18,11:19,32:20,33:21,34:22,35:23,
 36:48,37:49,38:50,39:51,40:52,41:53,42:54,43:55,7:56,28:57,29:58}
const TROOPS={"villager":24,"soldier":25,"archer":26,"cavalry":27,"siege":28,"tower":29,"farm":30,"warship":31,
 "scout":36,"armory":37,"stable":38,"academy":39,"rampart":40,"settle":41,"guard":42,"transport":43}
const COIN=14
const ANVIL=15
const ROLE=44
const WHEAT=59

var coin:ImageTexture
var relics:Array[AtlasTexture]=[]
var spells:Array[AtlasTexture]=[]

func _init():
 var disc=paintings[0].get_image().get_region(Rect2i(cell(paintings[0],3,2)))
 disc.convert(Image.FORMAT_RGBA8)
 var radius=disc.get_width()*.5
 for y in disc.get_height():
  for x in disc.get_width():
   if Vector2(x+.5-radius,y+.5-radius).length()>radius-2.: disc.set_pixel(x,y,Color.TRANSPARENT)
 disc.generate_mipmaps()
 coin=ImageTexture.create_from_image(disc)
 for role in Roster.TEAM_SIZE: views.append(sheet("res://ui/view%d.webp"%role))
 var atlas=sheet("res://ui/relics.webp")
 for row in 2:
  for column in 4:
   var tile=AtlasTexture.new()
   tile.atlas=atlas if row==0 else paintings[3]
   tile.region=cell(tile.atlas,0 if row==0 else 3,column)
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
 if role==Roster.WARRIOR: return [18,21,2,0][slot] if race in [0,3] else [26,24,17,27][slot]
 if race>0:
  match role:
   Roster.WIZARD: return 32+(race-1)*4+slot
   Roster.SHOOTER:
    if slot==3: return 28+race-1
 return role*4+slot

func icon(h,rect,id:int,tint=Color.WHITE):
 if ABILITIES.has(id):
  painting(h,rect,ABILITIES[id],tint)
  return
 # Three shared shooter controls keep their original painted tiles.
 h.draw_texture_rect_region(shared,rect,cell(shared,id/4,id%4),tint)

func painting(h,r,id,tint=Color.WHITE):
 if id==COIN:
  h.draw_texture_rect(coin,r,false,tint)
  return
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
 if a.role==Roster.WIZARD and h.Z.Arcana.human(a) and not shifted:
  if (j==0 and (a.spell.has("charge") or h.Z.Arcana.orb_ready(a,h.game.sim.clock))) or (j==3 and h.game.sim.crowns[a.t].has("summit")):
   empowered=true
   ready=true
   remaining=0.
 var wizard=a.role==Roster.WIZARD
 var x=card.position.x
 var cost=h.Z.COST
 var fraction=clampf(1.-remaining/duration,0.,1.)
 var p=card.get_center()
 var trainable=h.Build.P.can_train(a,j)
 var edge=h.GOLD if h.hovered(card) or empowered else (h.BRASS if ready else h.LINE)
 h.draw_rect(card.grow(3),Color("060b10"))
 if shifted:
  hue=h.Z.SHIFT_COLOR[j]
  var shade=Color.WHITE if ready else Color("6a7382")
  h.draw_texture_rect(spells[j],card,false,shade)
 else: icon(h,card,id,Color.WHITE if ready else (Color("b9c5cb") if trainable else Color("7e8794")))
 if wizard and not h.focused() and (j!=0 or h.Z.Arcana.human(a)):
  h.box(x+1,card.position.y,38,17,h.BASE)
  h.label(x+20,card.position.y+13,"Shift",12,h.GOLD if shifted else h.FAINT,h.bold,true)
 h.draw_rect(card,edge,false,2.)
 if remaining>0:
  h.draw_rect(card,Color("02091277"))
  h.draw_circle(p,card.size.x*.34,Color("120905bb"),true,-1,true)
  h.draw_arc(p,card.size.x*.37,0,TAU,48,Color("050508e8"),4.,true)
  h.draw_arc(p,card.size.x*.37,-PI/2,-PI/2+TAU*fraction,48,hue,3.,true)
  var clock="%.1f"%(ceilf(remaining*10.)*.1) if remaining<5 else str(ceili(remaining))
  h.label(p.x,p.y+6,clock,19 if h.focused() else 21,h.IVORY,h.bold,true)
 elif wizard and not ready and h.Build.P.rank(a,j)>0:
  h.box(card.end.x-29,card.end.y-20,28,19,h.BASE)
  h.label(card.end.x-15,card.end.y-5,str(cost if shifted else h.Z.cost(a,j)),14,h.TEAMS[1],h.bold,true)
 if empowered:
  h.draw_rect(card.grow(3),hue,false,2.)
  h.diamond(p.x,card.position.y,6,h.GOLD)
 var key=Rect2(x-3,card.end.y-21,25,24)
 if h.focused(): key=Rect2(x-2,card.end.y-18,21,21)
 h.draw_rect(key,h.BASE)
 h.draw_rect(key,edge,false,1.)
 h.label(key.get_center().x,key.end.y-5,h.KEYS[j],16,h.IVORY,h.bold,true)

func rank_badge(h,card,a,j,available):
 var rank=h.Build.P.rank(a,j)
 var p=card.position
 if available:
  h.draw_rect(card,h.GOLD,false,1.5)
  var add=Vector2(card.end.x-9,p.y+9)
  h.draw_circle(add,12,h.INK,true,-1,true)
  h.draw_circle(add,10.5,h.GOLD,true,-1,true)
  h.box(add.x-6,add.y-1,12,2,h.INK)
  h.box(add.x-1,add.y-6,2,12,h.INK)
 elif not rank:
  var gate=h.Build.P.gate(a,j)
  h.box(card.end.x-24,p.y,24,20,h.INK)
  if gate>a.level: h.label(card.end.x-12,p.y+15,"L%d"%gate,14,h.GOLD,h.bold,true)
  else: h.glyph("lock",card.end.x-12,p.y+10,h.FAINT,.65)
 if rank<=0: return
 var count=h.Build.P.GATES[j].size()
 var start=Vector2(p.x+6,p.y+3) if h.focused() else Vector2(p.x+4,p.y+24)
 for index in count:
  var mark=start+(Vector2.RIGHT if h.focused() else Vector2.DOWN)*index*8
  h.diamond(mark.x,mark.y,4.5,h.BASE)
  h.diamond(mark.x,mark.y,3.2,h.GOLD if index<rank else h.LINE)

func cast_bar(h,a,clock):
 var spell=a.spell
 var slot=spell.slot
 var shifted=spell.action>=h.Cmd.FROST
 var caption=h.Z.SHIFT_NAMES[slot] if shifted else h.Z.SKILLS[a.lineage][slot]
 var tint=h.Z.SHIFT_COLOR[slot] if shifted else [Color("76edc5"),Color("ffb078"),Color("96ccff"),Color("d9afff")][slot]
 var left=h.size.x*.5-185
 var top=h.size.y-206
 var progress=h.Z.progress(spell,clock)
 h.frame(left,top,370,55)
 var icon_box=Rect2(left+7,top+7,41,41)
 if shifted:
  h.draw_texture_rect(spells[slot],icon_box,false)
 else: icon(h,icon_box,skill_id(a.role,a.lineage,slot))
 h.draw_rect(icon_box,h.BRASS,false)
 h.label(left+61,top+24,caption,13 if caption.length()>14 else 17,h.IVORY,h.bold)
 h.label(left+199,top+24,"Space   Cancel",13,h.FAINT,h.bold)
 h.label(left+331,top+24,"%.1fs"%(ceilf(maxf(0.,spell.ends-clock)*10.)*.1),15,tint,h.bold,true)
 h.bar(left+61,top+34,294,8,progress,tint)
 h.diamond(left+61+294*progress,top+38,5,h.IVORY)

func wizard_tip(h,j,shifted,help):
 var mage=h.game.sim.u[h.game.me]
 var times=h.Z.Forest.CAST if h.Z.Forest.elf(mage) else h.Z.CAST_SECONDS
 if h.Z.Arcana.human(mage): times=h.Z.Arcana.CAST
 var timing="%.2fs cast   ·   "%(h.Z.SHIFT_SECONDS[j] if shifted else times[j])
 var other="Shift + %s   %s"%[h.KEYS[j],h.Z.SHIFT_NAMES[j]]
 if j==0 and not h.Z.Arcana.human(mage): other="Shift + Q   Center on yourself"
 if shifted: return timing+"%s   ·   %d MP   ·   Shared cooldown"%[h.Z.SHIFT_HELP[j],h.Z.COST]
 if h.Z.Arcana.human(mage): help=h.Z.Arcana.HELP[j]
 elif h.Z.Forest.elf(mage):
  help=["Heal 48 HP/s, doubled on other heroes. Channel within a 7 m area.",
   "Hold E to outline the patch. Tap for a circle. Roots slow 40% and deal 20/s until the heart falls. Trees yield wood.",
   "Sit within 6 m of trees or water. Restore 170 HP and 18 mana per second. Allies heal 32/s. Damage interrupts.",
   "Turn every unguarded tree within 10 m into a 30s fighter. Hold right click to preview."][j]
 elif mage.lineage==Roster.Race.DWARF:
  help=["Heal 45 HP, doubled on other heroes. Shield for 1.5s. Each rune hit extends the ward by 5 m.",
   "Deal 75 and slow for 3s. Targets inside the blast within 5 m of an activated rune are stunned for 1.5s.",
   "Call a 300 HP golem on clear ground. It carries your rune into battle for 16s.",
   "Build a V of rune walls for 12s. Aim Q or E at the sections to activate them."][j]
 else:
  help=["Heal 50 HP, doubled on other heroes. Jump to two injured allies for 40 each. Haste all for 3s.",
   "Deal 85, drain up to 45 HP. Jump to two extra foes for 45 each. Each jump reaches 6 m.",
   "Awaken an unguarded tree for 18s. Aim Q or E within 6 m of it to get four jumps.",
   "Three 55 damage pulses every 1.5s within 4 m. Break all sections to end the storm."][j]
 return timing+"%s   ·   %d MP   ·   %s"%[help,h.Z.cost(mage,j),other]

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
  h.label(center.x+9,center.y+81,"BLOCK" if success else "SHIELD",14,hue,h.bold,true)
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

func warrior_preview(h,a,shadow):
 var cam=h.game.world.cam
 if h.game.stroke.size():
  var points=PackedVector2Array()
  for p in h.W.trace_path(a.p,h.game.stroke):
   var pos=h.game.world.pos(p,.22)
   if cam.is_position_behind(pos): break
   points.append(cam.unproject_position(pos))
  if points.size()>1:
   h.draw_polyline(points,h.INK,9,true)
   h.draw_polyline(points,Color("98ffdb"),4,true)
   h.diamond(points[-1].x,points[-1].y,8,h.IVORY)
 if shadow:
  var angle=Vector2(sin(a.face),cos(a.face))
  var fan=PackedVector2Array([cam.unproject_position(h.game.world.pos(a.p))])
  for j in 17:
   var edge=h.game.world.pos(a.p+angle.rotated((j-8)*PI/32.)*9.,.1)
   if cam.is_position_behind(edge): return
   fan.append(cam.unproject_position(edge))
  h.draw_colored_polygon(fan,Color("ad78ff39"))
  h.draw_polyline(fan,Color("c8afff"),2,true)

func laurels(h,center,reveal):
 # A pair of opening laurel sprays keeps the result legible after
 # the initial flare and distinguishes the winner from the field roster.
 for side in [-1.,1.]:
  for i in 7:
   var angle=side*(.35+.274*i)
   var stem=Vector2(sin(angle),cos(angle))
   var edge=stem.orthogonal()*side
   var root=center+stem*24.
   var blade=clampf(reveal*2.-i*.15,0.,1.)
   if blade>.01:
    h.draw_colored_polygon(PackedVector2Array([root,root+(stem*5.+edge*2.)*blade,root+(stem*7.+edge*8.)*blade,root+edge*5.*blade]),Color(h.GOLD,.77*blade))
