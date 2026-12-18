extends RefCounted

# Strokes share a 24-unit canvas. Coordinates stay independent of the HUD scale.
const PATHS={
 "rampart":[[-11,8,-11,-8,-7,-8,-7,-4,-2,-4,-2,-8,2,-8,2,-4,7,-4,7,-8,11,-8,11,8,-11,8],[-11,2,11,2],[0,-3,0,2],[-5,2,-5,8],[5,2,5,8]],
 "tree":[[0,-11,-7,-3,-4,-3,-10,6,10,6,4,-3,7,-3,0,-11],[0,6,0,11]],
 "anchor":[[-3,-8,0,-11,3,-8,0,-5,-3,-8],[0,-5,0,10],[-5,-3,5,-3],[-10,2,-7,7,0,10,7,7,10,2],[-10,6,-10,2,-6,3],[6,3,10,2,10,6]],
 "warship":[[-11,3,11,3,6,9,-6,9,-11,3],[-2,3,-2,-11],[-2,-11,8,0,-2,0],[-5,-7,-10,0,-5,0]],
 "transport":[[-11,3,11,3,7,9,-7,9,-11,3],[-8,2,-8,-4,8,-4,8,2],[0,2,0,-4],[-4,-4,-4,-10,4,-10,4,-4]],
 "sail":[[-10,0,10,-10,2,11,-1,2,-10,0],[-1,2,10,-10]],
 "transfer":[[-10,-5,10,-5,5,-10],[10,-5,5,0],[10,5,-10,5,-5,0],[-10,5,-5,10]],
 "unseen":[[-10,0,-5,-6,0,-7,5,-6,10,0,5,6,0,7,-5,6,-10,0],[-9,10,9,-10]],
 "power":[[-9,9,6,-6],[-9,2,-2,9],[1,-5,10,-10,6,-1,0,5,-5,0,1,-5]],
 "heart":[[0,10,-10,0,-10,-5,-6,-9,-3,-9,0,-6,3,-9,6,-9,10,-5,10,0,0,10]],
 "blast":[[-4,-4,-10,-10,-10,-4],[-10,-10,-4,-10],[4,4,10,10,10,4],[10,10,4,10],[-4,4,-10,10],[4,-4,10,-10]],
 "prism":[[0,-11,9,-3,0,11,-9,-3,0,-11],[0,-11,0,11],[-9,-3,9,-3]],
 "bag":[[-10,-4,10,-4,9,10,-9,10,-10,-4],[-5,-1,-5,-8,0,-11,5,-8,5,-1]],
 "villager":[[-10,10,-9,4,-4,1,4,1,9,4,10,10,-10,10],[-4,-8,0,-11,4,-8,4,-5,0,-2,-4,-5,-4,-8]],
 "soldier":[[-9,-7,0,-11,9,-7,8,3,0,11,-8,3,-9,-7],[0,-10,0,10]],
 "archer":[[-9,-10,-1,-9,5,-5,7,0,5,5,-1,9,-9,10,-9,-10],[-11,0,11,0],[7,-4,11,0,7,4]],
 "scout":[[-11,0,-6,-6,0,-8,6,-6,11,0,6,6,0,8,-6,6,-11,0],[-3,0,0,-3,3,0,0,3,-3,0]],
 "cavalry":[[-8,10,-4,2,-9,4,-11,0,-4,-8,-5,-11,4,-8,9,-1,10,10,-8,10],[-4,-4,-2,-4],[4,-1,0,3,-1,9]],
 "siege":[[-11,4,10,4,4,-6,-4,4],[-5,-10,7,4],[-10,-7,-5,-10,0,-10],[-8,5,-8,9,-4,9,-4,5],[4,5,4,9,8,9,8,5]],
 "armory":[[-10,-5,-4,-11,4,-3,-2,3,-10,-5],[-1,-2,10,9],[10,-10,-10,10],[3,-10,10,-10,10,-3]],
 "stable":[[-9,-10,-9,1,-6,7,0,10,6,7,9,1,9,-10,4,-10,4,1,0,5,-4,1,-4,-10,-9,-10]],
 "academy":[[-10,-4,0,-11,10,-4,-10,-4],[-7,-1,-7,6],[0,-1,0,6],[7,-1,7,6],[-10,9,10,9]],
 "tower":[[-8,10,-6,-2,-10,-5,-10,-10,-5,-10,-5,-6,-2,-6,-2,-10,2,-10,2,-6,5,-6,5,-10,10,-10,10,-5,6,-2,8,10,-8,10],[0,10,0,4]],
 "map":[[-10,-7,-3,-10,3,-7,10,-10,10,7,3,10,-3,7,-10,10,-10,-7],[-3,-10,-3,7],[3,-7,3,10]],
 "flag":[[-7,11,-7,-10,2,-10,4,-8,10,-8,8,-3,10,2,3,2,1,0,-7,0]],
 "home":[[-11,0,0,-10,11,0],[-8,-2,-8,10,8,10,8,-2],[0,10,0,3]],
 "chat":[[-10,-8,10,-8,10,5,1,5,-6,10,-6,5,-10,5,-10,-8],[-6,-2,6,-2]],
 "mic":[[-4,-8,0,-11,4,-8,4,-2,0,1,-4,-2,-4,-8],[-8,-2,-7,3,0,6,7,3,8,-2],[0,6,0,10],[-4,10,4,10]],
 "wheel":[[0,-11,10,-5,10,5,0,11,-10,5,-10,-5,0,-11],[0,-11,0,11],[-10,-5,10,5],[-10,5,10,-5]],
 "roster":[[-10,-9,10,-9,10,9,-10,9,-10,-9],[-5,-8,-5,9],[-10,-3,10,-3],[-10,3,10,3]],
 "hud":[[-11,-8,11,-8,11,8,-11,8,-11,-8],[-7,-4,-4,-4,-4,2,-7,2,-7,-4],[-1,4,7,4]],
 "clock":[[0,-10,7,-7,10,0,7,7,0,10,-7,7,-10,0,-7,-7,0,-10],[0,-6,0,0,5,2]],
 "cart":[[-11,-8,-7,-8,-3,5,7,5,10,-4,-6,-4],[-3,8,-3,10],[6,8,6,10]],
 "expand":[[-10,-2,-10,-10,-2,-10],[2,-10,10,-10,10,-2],[10,2,10,10,2,10],[-2,10,-10,10,-10,2]],
 "arrow":[[-10,0,10,0],[3,-7,10,0,3,7]],
 "check":[[-10,0,-3,7,10,-8]],
 "plus":[[-10,0,10,0],[0,-10,0,10]],
 "guard":[[-9,-7,0,-11,9,-7,8,3,0,11,-8,3,-9,-7],[0,-10,0,10]],
 "pick":[[-9,10,6,-7],[-6,-7,1,-9,7,-7,10,-1,10,4]],
 "hold":[[-5,-9,-5,9],[5,-9,5,9]],
 "march":[[-10,-8,-1,0,-10,8],[0,-8,9,0,0,8]],
 "cycle":[[-10,-1,-7,-7,0,-10,9,-5],[9,-10,9,-4,3,-4],[10,1,7,7,0,10,-9,5],[-9,10,-9,4,-3,4]],
 "settle":[[-11,-1,-2,-10,7,-1],[-8,-3,-8,9,0,9],[6,1,6,10],[2,5,10,5]],
 "clear":[[-8,-8,8,8],[8,-8,-8,8]],
 "lock":[[-8,-1,8,-1,8,10,-8,10,-8,-1],[-5,-1,-5,-7,0,-10,5,-7,5,-1],[0,3,0,6]]
}

var strokes={}

func _init():
 for key in PATHS:
  var lines=[]
  for path in PATHS[key]:
   var points=PackedVector2Array()
   for i in range(0,path.size(),2): points.append(Vector2(path[i],path[i+1]))
   lines.append(points)
  strokes[key]=lines
 bake()

# A single tintable atlas keeps repeated map pips, command glyphs and
# selection rings in sprite batches. Only shapes are cached, never units.
const CELL=64
const COLUMNS=8
var regions={}
var sheet:ImageTexture

func reserve(key):
 var i=regions.size()
 var origin=Vector2i(i%COLUMNS,i/COLUMNS)*CELL
 regions[key]=Rect2(Vector2(origin),Vector2.ONE*CELL)
 return origin

# Resource symbols have several fixed colors. Rasterize once at atlas
# resolution so all map sizes can draw each symbol with a single stamp.
const SITE_COLORS=[Color("ffd263"),Color("8ccd7a"),Color("c1c5db"),Color("59c6ff")]
const OUTLINE=Color("091622")
const FOREST=[[-7,6,-4,0,-6,0,0,-10,6,0,4,0,7,6],[-5,5,-2,-1,-4,-1,0,-7,4,-1,2,-1,5,5],[0,-7,4,-1,2,-1,5,5,0,5]]
const QUARRY=[[-10,6,-2,-8,2,-2,5,-5,11,6],[-7,5,-2,-5,4,5],[1,5,5,-2,9,5]]

func bake_sites(pixels):
 for index in 4:
  var origin=reserve("site"+str(index))
  # Keep the dark outline in transparent texels so mipmaps have no white fringe.
  pixels.fill_rect(Rect2i(origin,Vector2i(CELL,CELL)),Color(OUTLINE,0.))
  var color=SITE_COLORS[index]
  var polygons=[]
  if index in [1,2]:
   for path in (FOREST if index==1 else QUARRY):
    var points=PackedVector2Array()
    for i in range(0,path.size(),2): points.append(Vector2(path[i],path[i+1]))
    polygons.append(points)
  for y in CELL:
   for x in CELL:
    var p=Vector2(x-31.5,y-31.5)*(24./CELL)
    var ink=OUTLINE
    match index:
     0:
      var d=p.length()
      if d>8.: continue
      if d<6.7: ink=Color("ffe291") if p.y<0 else Color("c5802d")
      if d<5.2: ink=Color("d88b2a") if p.x+p.y<0. else Color("f6b947")
      if absf(p.x)+absf(p.y)<3.6: ink=Color("fff1ab")
     1,2:
      if Geometry2D.is_point_in_polygon(p,polygons[2]): ink=Color("399467" if index==1 else "889ebd")
      elif Geometry2D.is_point_in_polygon(p,polygons[1]): ink=color.lightened(.34) if p.y< -2 else color
      elif not Geometry2D.is_point_in_polygon(p,polygons[0]): continue
     3:
      if p.distance_squared_to(Vector2(-1,2))<1.69: ink=Color("fff4d9")
      elif p.distance_squared_to(Vector2.DOWN)<16. or (p.y<=0. and absf(p.x)*1.75<=p.y+7.): ink=color.lerp(Color("087ad4"),clampf((p.x+p.y+1.)/7.,0.,1.))
      elif p.length_squared()>36.: continue
    pixels.set_pixelv(origin+Vector2i(x,y),ink)

func bake():
 var pixels=Image.create(CELL*COLUMNS,CELL*COLUMNS,false,Image.FORMAT_RGBA8)
 pixels.fill(Color(1,1,1,0))
 for key in strokes:
  var origin=reserve(key)
  for path in strokes[key]:
   for i in range(1,path.size()):
    var a=path[i-1]*2.+Vector2(32,32)
    var b=path[i]*2.+Vector2(32,32)
    var lo=a.min(b).floor()-Vector2(4,4)
    var hi=a.max(b).ceil()+Vector2(4,4)
    for y in range(int(lo.y),int(hi.y)):
     for x in range(int(lo.x),int(hi.x)):
      var p=Vector2(x+.5,y+.5)
      var distance=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
      var alpha=1.-smoothstep(1.15,3.05,distance)
      var at=origin+Vector2i(x,y)
      if alpha>pixels.get_pixelv(at).a: pixels.set_pixelv(at,Color(1,1,1,alpha))
 for key in ["disc","dot","diamond",1,2,3,4,5,6,7,8]:
  var origin=reserve(key)
  for y in CELL:
   for x in CELL:
    var p=Vector2(x-31.5,y-31.5).abs()
    var d=p.x+p.y if key is String and key=="diamond" else p.length()
    var edge=d-24.
    var feather=4. if key is String and key=="dot" else 1.7
    if key is int: edge=absf(edge)-float(key)
    var alpha=1.-smoothstep(-feather,feather,edge)
    pixels.set_pixelv(origin+Vector2i(x,y),Color(1,1,1,alpha))
 bake_sites(pixels)
 pixels.generate_mipmaps()
 sheet=ImageTexture.create_from_image(pixels)

func stamp(hud,key,p:Vector2,c:Color,half:float):
 var size=Vector2.ONE*half
 hud.draw_texture_rect_region(sheet,Rect2(p-size,size*2.),regions[key],c)

func ring(hud,p,r,c,width):
 if r<3. or r>19. or width>r*.55:
  hud.draw_arc(p,r,0,TAU,clampi(ceili(r*2.),12,42),c,width,r>=6.)
  return
 stamp(hud,clampi(roundi(12.*width/r),1,8),p,c,r*4./3.)

func paint(hud,key:String,p:Vector2,c:Color,scale_factor:float):
 stamp(hud,key,p,c,16.*scale_factor)
