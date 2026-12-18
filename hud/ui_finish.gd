extends RefCounted

const Art=preload("res://hud/hud_art.gd")
enum { LEATHER, DAMASK, WALNUT, BRASS }
var materials=Art.sheet("res://ui/bindings.webp")
var book=Art.sheet("res://ui/codex.webp")
var corner:ImageTexture

func _init():
 var svg='''<svg width="80" height="80" viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
 <path fill="#452f1c" stroke="#d3a262" d="M2 2H74L32 6 18 13 13 18 6 32 2 74Z"/>
 <path fill="#ffe3a6" d="M1 1H57L16 4 5 15 1 60Z"/>
 <path fill="none" stroke="#ab824a" stroke-width="1.6" d="M11 60V28L28 11H60M13 36Q16 18 40 16Q19 19 16 40Z"/>
 <path fill="#240e08" stroke="#e7ba73" stroke-width="1.6" d="M4 12L12 4 20 12 12 20Z"/>
 <path fill="#fff2bd" d="M8 12L12 8 16 12 12 16Z"/></svg>'''
 var image=Image.new()
 image.load_svg_from_string(svg,2.)
 image.generate_mipmaps()
 corner=ImageTexture.create_from_image(image)

# Crop a matching aspect from the atlas so tooling keeps its proportions.
func surface(h,r,index,opacity=1.):
 var side=materials.get_width()*.5
 var span=r.size*minf((side-8.)/maxf(r.size.x,r.size.y),1.)
 var center=Vector2(index%2+.5,index/2+.5)*side
 h.draw_texture_rect_region(materials,r,Rect2(center-span*.5,span),Color(1,1,1,opacity))

func frame(h,r):
 var large=r.size.y>=96 and r.size.x>=240
 var grand=r.size.y>=240 and r.size.x>=460
 var edge=h.BRASS if large else Color("916a49")
 h.draw_rect(Rect2(r.position+Vector2(-2,2),r.size+Vector2(4,3)),Color("01040990"))
 surface(h,r,WALNUT)
 h.gradient(r,Color("391d1199"),Color("0d0504bf"))
 if large:
  surface(h,r.grow(-5),LEATHER,.72)
  if grand:
   var band=Rect2(r.position+Vector2(5,5),Vector2(r.size.x-10,66))
   surface(h,band,DAMASK,.87)
   h.gradient(band,Color("93271544"),Color("190906bd"))
   h.box(band.position.x,band.end.y,band.size.x,1,Color(edge,.45))
  h.draw_rect(r.grow(-4),Color(edge,.29),false,1.)
  h.gradient(Rect2(r.position,r.size*Vector2(1,.28)),Color("b47c4822"),Color("b47c4800"))
 h.draw_rect(r,edge,false,1.)
 if large:
  var side=42 if grand else 20
  for dx in [-1,1]:
   for dy in [-1,1]:
    var flip=Vector2(dx,dy)
    h.draw_set_transform(r.get_center()-r.size*.5*flip,0,flip)
    h.draw_texture_rect(corner,Rect2(-1,-1,side,side),false)
  h.draw_set_transform(Vector2.ZERO)
 if grand:
  for y in [r.position.y,r.end.y]:
   h.ornament(r.get_center().x,y,r.size.x*.32,h.GOLD)

func entry(h,field:LineEdit,points:int):
 var normal=StyleBoxFlat.new()
 normal.bg_color=Color("21120d")
 normal.border_color=h.LINE
 normal.set_border_width_all(1)
 normal.content_margin_left=13
 normal.content_margin_right=13
 var focus=normal.duplicate()
 focus.draw_center=false
 focus.border_color=h.GOLD
 focus.set_border_width_all(2)
 field.add_theme_font_override("font",h.body)
 field.add_theme_font_size_override("font_size",points)
 field.add_theme_stylebox_override("normal",normal)
 field.add_theme_stylebox_override("focus",focus)
 field.add_theme_color_override("font_color",h.IVORY)
 field.add_theme_color_override("font_placeholder_color",h.FAINT)
 field.add_theme_color_override("caret_color",h.GOLD)
 field.add_theme_color_override("selection_color",Color("72431d"))

func face(h,r,hover=false,selected=false,accent=Color("ebba71")):
 var tint=Color("cd392456") if selected else Color("7e47232b")
 var edge=accent if hover or selected else Color("85603d")
 h.draw_rect(r.grow(1),Color("100804"))
 surface(h,r,DAMASK if selected else WALNUT)
 h.gradient(r,tint.lightened(.18) if hover else tint,Color("14070388"))
 h.draw_rect(r,edge,false,1.)
 h.box(r.position.x+2,r.position.y+2,r.size.x-4,1,Color(edge,.37))
 if selected or hover:
  h.gradient(r,Color(accent,.13),Color(accent,0.),true)
  h.box(r.position.x,r.position.y+2,3,r.size.y-4,accent)
  h.draw_rect(r.grow(-3),Color(accent,.37),false,1.)

func gold(h,r,hover):
 h.draw_rect(r.grow(2),Color("1d1009"))
 h.gradient(r,Color("fff2b4") if hover else Color("ffda8a"),Color("db9841") if hover else Color("b87630"))
 surface(h,r,BRASS,.32)
 h.draw_rect(r,Color("ffd987"),false,1.)
 h.draw_rect(r.grow(-2),Color("895123"),false,1.)
 h.box(r.position.x+3,r.position.y+3,r.size.x-6,1,Color("ffecb3"))
 if r.size.x>170:
  for x in [r.position.x+14,r.end.x-14]:
   h.diamond(x,r.get_center().y,4,Color("815629"))

# Use an inset plate for a status that occupies a button's place.
func inset(h,r):
 h.draw_rect(r,Color("140e0ce8"))
 h.draw_rect(r,Color(h.LINE,.45),false)
 h.box(r.position.x+1,r.end.y-2,r.size.x-2,1,Color(h.BRASS,.22))

# Pointed fabric with a continuous weave across the hem. All coordinates
# are in canvas space, so the same pattern fits the hall and small tabs.
static func hem(r):
 return minf(r.size.x*.28,r.size.y*.22)

static func on_cloth(r,p):
 if not r.has_point(p): return false
 return r.end.y-p.y>=hem(r)*absf(p.x-r.get_center().x)/(r.size.x*.5)

func pennant(h,r,selected,hover=false):
 var x=r.position.x
 var y=r.position.y
 var w=r.size.x
 var base=r.end.y
 var tip=hem(r)
 var mid=r.get_center().x
 var edge=h.GOLD if selected or hover else h.BRASS
 var cloth=PackedVector2Array([r.position,Vector2(x+w,y),Vector2(x+w,base-tip),Vector2(mid,base),Vector2(x,base-tip)])
 var uv=PackedVector2Array()
 for point in cloth:
  uv.append(Vector2(.56,.02)+(point-r.position)/r.size*Vector2(.37,.46))
 var shade=Color("ef5942") if selected else Color("815541")
 if hover: shade=shade.lightened(.18)
 h.draw_colored_polygon(cloth,Color("170805"))
 h.draw_colored_polygon(cloth,shade,uv,materials)
 h.draw_colored_polygon(cloth,Color("b622184f") if selected else Color("1d100d69"))
 h.gradient(Rect2(x,y,w,tip),Color("0a0201af"),Color("0a020100"))
 cloth.append(cloth[0])
 h.draw_polyline(cloth,edge,2.,true)
 var seam=PackedVector2Array()
 for point in cloth:
  seam.append(r.get_center()+(point-r.get_center())*(Vector2.ONE-Vector2(16,20)/r.size))
 h.draw_polyline(seam,Color(edge,.58),1.,true)
 h.diamond(mid,base-15,5,edge)
 h.gradient(Rect2(x-6,y-4,w+12,8),Color("ffdf98"),Color("703b17"))
 for end in [x-7,x+w+7]:
  h.diamond(end,y,6,edge)
  h.diamond(end,y,3,h.INK)

func deck(h,r):
 h.draw_rect(r.grow(3),Color("100703e8"))
 surface(h,r,WALNUT)
 h.gradient(r,Color("6b341331"),Color("100401b0"))
 h.draw_rect(r,h.BRASS,false,1.)
 h.draw_rect(r.grow(-3),Color("ffdd8e50"),false,1.)
 for x in [r.position.x+5,r.end.x-5]:
  for y in [r.position.y+5,r.end.y-5]:
   h.draw_circle(Vector2(x,y),2.5,h.INK)
   h.draw_circle(Vector2(x,y-.5),1.6,h.BRASS)

# Use the unprinted center of the right leaf, clear of the spine and corners.
func parchment(h,r):
 h.draw_rect(r.grow(2),h.INK)
 h.draw_texture_rect_region(book,r,Rect2(932,85,660,756))
 h.gradient(r,Color("84391816"),Color("6b300933"))
 h.draw_rect(r,h.BRASS,false,1.)
 h.draw_rect(r.grow(-4),Color("74341699"),false,1.)
