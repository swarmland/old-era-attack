extends RefCounted

# Trails start at abutments, skirt the camp centers and meet at forks.
# One distance field supplies the atlas, movement and both ground shaders.
const Isles=preload("res://sim/archipelago.gd")
const TRACKS=[
 # Headland approaches between the trail junctions and bridge towers.
 [-369,241,-327,217],
 [-218,157,-267,184],
 [379,-206,334,-166],
 [226,-69,281,-118],
 [-425,181,-431,141],
 [-449,29,-442,72],
 [374,-247,326,-265],
 [214,-307,260,-290],
 [-370,-19,-296,9],
 [-147,64,-227,34],
 [115,-276,107,-212],
 [91,-77,99,-142],
 [-339,-310,-299,-274,-288,-238,-256,-216,-235,-190],
 [-79,0,-110,-39,-118,-79,-154,-107,-186,-132],
 [-401,240,-388,240,-369,241],
 [-388,240,-386,220,-395,197,-410,185,-425,181],
 [401,-240,387,-240,374,-247],
 [387,-240,379,-206],
 [-449,29,-455,10,-449,-11,-430,-26,-400,-23,-370,-19],
 [-449,-11,-470,-12],
 [-430,-26,-420,-46,-394,-66,-370,-68],
 [-370,-19,-366,-42,-370,-68],
 [-48,-301,-12,-313,16,-314,48,-305,77,-308,106,-303,115,-276],
 [106,-303,131,-318,157,-320,186,-313,214,-307],
 [-339,-310,-365,-321,-392,-314,-416,-314,-440,-331,-468,-326,-494,-316],
 [-416,-314,-442,-289,-467,-293],
 [-440,-331,-415,-351,-391,-351,-365,-321],
 [-218,157,-189,158,-165,144,-150,118,-121,101,-92,75,-75,47,-78,22,-79,0],
 [-147,64,-131,72,-121,101],
 [-79,0,-64,0],
 [226,-69,243,-36,216,-20,181,-13,159,-9,121,-19,86,-10,65,0],
 [91,-77,84,-59,86,-34,86,-10],
 [-165,144,-128,160,-88,154,-54,168,-21,180,16,161,41,132,80,125,115,92,125,57,121,23,121,-19],
 [41,132,29,89,18,61,21,29,30,10],
 [80,125,94,156,98,181,137,191,170,166,201,137,229,111,243,78,228,42,216,-20],
 [243,78,284,75,314,99,333,134,310,163,268,174,225,158,201,137],
 [284,75,315,50,320,22,301,-9,243,-36],
 [86,-34,109,-51,147,-63,183,-54,216,-20]
]
const FADE=4.
static var field:Image

static func bake():
 if field: return field
 Isles.bake()
 field=Image.create(int(Isles.EXTENT.x),int(Isles.EXTENT.y),false,Image.FORMAT_R8)
 for path in TRACKS:
  for i in range(2,path.size(),2):
   paint(Vector2(path[i-2],path[i-1]),Vector2(path[i],path[i+1]))
 return field

static func paint(start,end):
 var low=Vector2i(start.min(end)-Vector2.ONE*FADE)
 var high=Vector2i(start.max(end)+Vector2.ONE*FADE)
 for y in range(low.y,high.y):
  for x in range(low.x,high.x):
   var p=Vector2(x+.5,y+.5)
   var d=p.distance_to(Geometry2D.get_closest_point_to_segment(p,start,end))
   if d>=FADE or Isles.region(p)<0: continue
   var at=Vector2i(x,y)+Isles.HALF
   var strength=1.-d/FADE
   if strength>field.get_pixelv(at).r: field.set_pixelv(at,Color(strength,0,0))

static func on_trail(p:Vector2):
 if not field: bake()
 return p.abs().x<=Isles.LIMIT.x and absf(p.y)<=Isles.LIMIT.y and field.get_pixelv(Vector2i(p.floor())+Isles.HALF).r>.52
