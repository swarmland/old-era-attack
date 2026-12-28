extends RefCounted

# Trails start at abutments, skirt the camp centers and meet at forks.
# One distance field supplies the atlas, movement and both ground shaders.
const Isles=preload("res://archipelago.gd")
const TRACKS=[
 [-281,156,-268,156,-249,157],
 [-268,156,-266,136,-275,113,-290,101,-305,97],
 [281,-156,267,-156,254,-163],
 [267,-156,263,-138,271,-118,286,-108,291,-90],
 [-305,41,-311,22,-305,1,-286,-14,-256,-11,-226,-7],
 [-305,1,-326,0],
 [-286,-14,-276,-34,-250,-54,-226,-56],
 [-226,-7,-222,-30,-226,-56],
 [-72,-157,-36,-169,-8,-170,24,-161,53,-164,82,-159,91,-132],
 [82,-159,107,-174,133,-176,162,-169,190,-163],
 [-177,-154,-203,-165,-230,-158,-254,-158,-278,-175,-306,-170,-332,-160],
 [-254,-158,-280,-133,-305,-137],
 [-278,-175,-253,-195,-229,-195,-203,-165],
 [-218,157,-189,158,-165,144,-150,118,-121,101,-92,75,-75,47,-78,22,-79,0],
 [-147,64,-131,72,-121,101],
 [-79,0,-64,0],
 [291,-50,275,-39,243,-36,216,-20,181,-13,159,-9,121,-19,86,-10,65,0],
 [91,-77,84,-59,86,-34,86,-10],
 [-165,144,-128,160,-88,154,-54,168,-21,180,16,161,41,132,80,125,115,92,125,57,121,23,121,-19],
 [41,132,29,89,18,61,21,29,30,10],
 [80,125,94,156,98,181,137,191,170,166,201,137,229,111,243,78,228,42,216,-20],
 [243,78,284,75,314,99,333,134,310,163,268,174,225,158,201,137],
 [284,75,315,50,320,22,301,-9,275,-39],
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
