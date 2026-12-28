extends RefCounted

# Coordinates are metres, +Y south. The castle kit uses city-local coordinates.
const LIMIT=Vector2(570,414)
const EXTENT=LIMIT*2.+Vector2(12,12)
const HALF=Vector2i(EXTENT*.5)
const OFFSET=Vector2(-327,240)
const TOWN=OFFSET+Vector2(-86,0)
const CITY_SHIFT=Vector3(OFFSET.x,0,OFFSET.y)
const MAIN=0
const WEST=3
const NORTH=4
const HAVEN=5
const HALF_DECK=4.5
const NAMES=["Crownlands","Tide","Ember","Westwatch","Northreach","Eldergold"]
# Shores in clockwise order. Each water channel stays open beneath crossings.
const COASTS=[
 [-233,150,-212,112,-187,110,-171,67,-138,50,-116,7,-83,-10,-55,-44,-25,-47,-17,-68,36,-69,74,-85,124,-82,166,-103,208,-90,
  242,-71,270,-76,299,-54,342,-72,374,-50,385,7,370,30,383,70,353,108,377,147,368,185,327,224,
  268,212,219,227,177,207,120,226,97,215,42,228,-17,214,-65,227,-112,209,-164,222,-205,202,-224,184],
 [-490,238,-465,190,-438,187,-423,162,-388,167,-362,183,-371,216,-359,239,-374,269,-402,294,-446,304,-475,283],
 [490,-238,465,-190,438,-187,423,-162,388,-167,362,-183,371,-216,359,-239,374,-269,402,-294,446,-304,475,-283],
 [-511,5,-499,-51,-456,-78,-420,-68,-383,-100,-335,-84,-320,-62,-351,-36,-362,-12,-409,21,-443,43,-491,36],
 [-97,-301,-55,-346,-13,-339,31,-362,91,-350,114,-362,157,-341,208,-345,234,-315,208,-284,148,-278,106,-261,74,-274,36,-255,-8,-267,-46,-254,-86,-267],
 [-539,-324,-513,-364,-465,-377,-430,-364,-385,-378,-346,-366,-313,-334,-323,-298,-353,-266,-406,-275,-452,-251,-509,-270]
]
# Endpoint owners, then the two abutments. All spans are bidirectional.
const SPANS=[
 [1,0,-369,241,-218,157],
 [2,0,379,-206,226,-69],
 [1,3,-425,181,-449,29],
 [2,4,374,-247,214,-307],
 [3,0,-370,-19,-147,64],
 [4,0,115,-276,91,-77],
 [5,0,-339,-310,-79,0]
]
static var polygons=[]
static var decks=[]
static var terrain:Image
static var surface:Image
static var shoals:Image
static var dry_cells=0

static func offset(t:int) -> Vector2:
 return OFFSET*(1-2*t)

static func bake():
 if terrain: return
 terrain=Image.create(int(EXTENT.x),int(EXTENT.y),false,Image.FORMAT_R8)
 for i in COASTS.size():
  var poly=PackedVector2Array()
  var values=COASTS[i]
  for j in range(0,values.size(),2): poly.append(Vector2(values[j],values[j+1]))
  polygons.append(poly)
  raster(poly,i+1,terrain)
 surface=terrain.duplicate()
 for span in SPANS:
  var a=Vector2(span[2],span[3])
  var b=Vector2(span[4],span[5])
  var n=a.direction_to(b).orthogonal()*HALF_DECK
  var deck=PackedVector2Array([a+n,b+n,b-n,a-n])
  decks.append(deck)
  raster(deck,8,surface)

static func raster(poly,code,img):
 var half=EXTENT*.5
 for row in img.get_height():
  var crossings=[]
  var z=row-half.y+.5
  for j in poly.size():
   var a=poly[j-1]
   var b=poly[j]
   if (a.y>z)!=(b.y>z): crossings.append(roundi(half.x+lerpf(a.x,b.x,(z-a.y)/(b.y-a.y))))
  crossings.sort()
  for j in range(0,crossings.size(),2):
   var x=maxi(0,crossings[j])
   var width=mini(img.get_width(),crossings[j+1])-x
   if width>0:
    if img==terrain: dry_cells+=width
    img.fill_rect(Rect2i(x,row,width,1),Color(code/255.,0,0))

# Bake distance bands once, keeping the ocean shader to one shore lookup.
static func shallows():
 if shoals: return shoals
 bake()
 shoals=Image.create(terrain.get_width(),terrain.get_height(),false,Image.FORMAT_R8)
 for step in range(16,0,-1):
  for poly in polygons:
   for ring in Geometry2D.offset_polygon(poly,step):
    raster(ring,(17-step)*15,shoals)
 return shoals

static func region(p:Vector2) -> int:
 if not terrain: bake()
 if absf(p.x)>LIMIT.x or absf(p.y)>LIMIT.y: return -1
 return roundi(terrain.get_pixel(floori(p.x)+HALF.x,floori(p.y)+HALF.y).r*255.)-1

static func walkable(p:Vector2) -> bool:
 if not surface: bake()
 return absf(p.x)<=LIMIT.x and absf(p.y)<=LIMIT.y and surface.get_pixel(floori(p.x)+HALF.x,floori(p.y)+HALF.y).r>0.

static func bridge(p:Vector2) -> bool:
 return walkable(p) and surface.get_pixel(floori(p.x)+HALF.x,floori(p.y)+HALF.y).r>.029

# Reuse row spans across clearance classes and every geometry rebuild.
static var masks={}
static func block_water(grid,cell_size,sea=false):
 if not surface: bake()
 var key=Vector2(cell_size,int(sea))
 if not masks.has(key):
  var blocks:Array[Rect2i]=[]
  var bounds=grid.region
  for y in range(bounds.position.y,bounds.end.y):
   var start=bounds.position.x
   for x in range(bounds.position.x,bounds.end.x):
    var p=Vector2(x,y)*cell_size
    var blocked=region(p)>=0 if sea else not walkable(p)
    if not blocked and sea:
     for step in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
      if region(p+step*3.4)>=0:
       blocked=true
       break
    if not blocked and not sea:
     for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
      if not walkable(p+d*1.2):
       blocked=true
       break
    if not blocked:
     if start<x: blocks.append(Rect2i(start,y,x-start,1))
     start=x+1
   # Flush the row explicitly. The eastern map edge is also open sea,
   # so a sentinel cell there would fail the land clearance check.
   if start<bounds.end.x: blocks.append(Rect2i(start,y,bounds.end.x-start,1))
  masks[key]=blocks
 for rect in masks[key]: grid.fill_solid_region(rect)
