extends RefCounted

const Art=preload("res://hud_art.gd")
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
 surface(h,r,LEATHER)
 h.gradient(r,Color("44261952"),Color("090404ad"))
 if large:
  surface(h,r.grow(-4),DAMASK,.17)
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

func face(h,r,hover=false,selected=false,accent=Color("ebba71")):
 var tint=Color("ac3c204d") if selected else Color("89552c33")
 var edge=accent if hover or selected else Color("85603d")
 h.draw_rect(r.grow(1),Color("100804"))
 surface(h,r,DAMASK if selected else WALNUT)
 h.gradient(r,tint.lightened(.18) if hover else tint,Color("14070388"))
 h.draw_rect(r,edge,false,1.)
 h.box(r.position.x+2,r.position.y+2,r.size.x-4,1,Color(edge,.37))
 if selected or hover:
  h.gradient(r,Color(accent,.13),Color(accent,0.),true)
  h.box(r.position.x,r.position.y+2,3,r.size.y-4,accent)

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
