extends RefCounted

# A shared crown for all watchtowers. Heights are relative to the sentry's feet.
const DECK=preload("res://sim/garrison.gd").DECK
const STONE=Color("c4b59f")
const CAP=Color("dbcbb0")
const OAK=Color("ae8255")
const IRON=Color("58606a")
const COUNT=10
const STEP=TAU/COUNT
var surface=SurfaceTool.new()

func face(a,b,c,d,pigment,kind=.4):
 var normal=(b-a).cross(c-a).normalized()
 surface.set_normal(normal)
 surface.set_color(Color(pigment,kind))
 for v in ([a,c,b] if a==d else [a,c,b,a,d,c]):
  var cavity=clampf((Vector2(v.x,v.z).length()-.53)*1.6,0.,.8) if kind==.6 else clampf(-normal.y,0.,1.)
  surface.set_uv2(Vector2(cavity,0))
  surface.add_vertex(v+Vector3.UP*DECK)

static func radial(angle,point):
 return Vector3(sin(angle)*point.x,point.y,cos(angle)*point.x)

# Sweep a closed radial cross section. Sloped edges catch the sun along the coping.
func sweep(start,width,steps,profile,color,ends=false,kind=.4):
 for j in steps:
  var a=start+width*j/steps
  var b=start+width*(j+1)/steps
  for i in profile.size():
   var u=profile[i-1]
   var v=profile[i]
   face(radial(a,u),radial(b,u),radial(b,v),radial(a,v),color,kind)
 if ends:
  for angle in [start,start+width]:
   var corners=[]
   for point in profile: corners.append(radial(angle,point))
   if angle!=start: corners.reverse()
   for i in range(1,corners.size()-1):
    face(corners[0],corners[i],corners[i+1],corners[0],color,kind)

func course(angle,span,inner,outer,bottom,top,color,segments):
 var bevel=minf(.027,(top-bottom)*.27)
 sweep(angle-span*.5,span,segments,[Vector2(inner,bottom),Vector2(outer-bevel,bottom),Vector2(outer,bottom+bevel),
  Vector2(outer,top-bevel),Vector2(outer-bevel,top),Vector2(inner+bevel,top),Vector2(inner,top-bevel)],color,true)

func deck(detailed):
 # The ends run under the stone lip. A dark subfloor shows through the joints.
 var count=13 if detailed else 7
 var pitch=2./count
 for row in count:
  var x=-1.+row*pitch
  var right=x+pitch
  var a=sqrt(maxf(0.,1.05-x*x))
  var b=sqrt(maxf(0.,1.05-right*right))
  var y=.001*(row%3)
  face(Vector3(x,y,-a),Vector3(x,y,a),Vector3(right-.008,y,b),Vector3(right-.008,y,-b),OAK.darkened(.044*((row*7)%5)),.6)
 face(Vector3(-.9,-.025,-.9),Vector3(-.9,-.025,.9),Vector3(.9,-.025,.9),Vector3(.9,-.025,-.9),Color("221911"),.6)
 if not detailed: return
 # Recessed access hatch with two wrought straps and a pull.
 for x in [-.37,.37]:
  face(Vector3(x-.015,.005,.18),Vector3(x-.015,.005,.74),Vector3(x+.015,.005,.74),Vector3(x+.015,.005,.18),IRON,.8)
 for z in [.18,.74]:
  face(Vector3(-.38,.006,z-.02),Vector3(-.38,.006,z+.02),Vector3(.38,.006,z+.02),Vector3(.38,.006,z-.02),IRON,.8)
 for x in [-.24,.24]:
  face(Vector3(x-.034,.009,.17),Vector3(x-.034,.009,.48),Vector3(x+.034,.009,.48),Vector3(x+.034,.009,.17),IRON,.8)
 face(Vector3(-.094,.009,.61),Vector3(-.094,.009,.68),Vector3(.094,.009,.68),Vector3(.094,.009,.61),Color("ba8135"),.2)

func build(material,detailed):
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 deck(detailed)
 # Battered stone plinth with a narrower drip course at the foot of the shaft.
 sweep(0.,TAU,24 if detailed else 12,[Vector2(1.12,-DECK),Vector2(1.342,-DECK),Vector2(1.342,.13-DECK),
  Vector2(1.29,.17-DECK),Vector2(1.282,.296-DECK),Vector2(1.226,.35-DECK),Vector2(1.12,.35-DECK)],STONE.darkened(.21))
 var segments=4 if detailed else 2
 sweep(0.,TAU,COUNT*segments,[Vector2(.88,-.12),Vector2(1.2,-.16),Vector2(1.31,-.07),Vector2(1.31,.065),Vector2(.88,.065)],STONE.darkened(.22))
 if detailed:
  sweep(0.,TAU,COUNT*segments,[Vector2(1.27,-.09),Vector2(1.338,-.065),Vector2(1.338,-.03),Vector2(1.29,-.02)],Color("bc8847"),false,.2)
 for i in COUNT:
  var angle=i*STEP
  var color=STONE.darkened(.035*((i*7)%4))
  if detailed:
   for j in 2:
    course(angle+j*STEP*.5,.305,.875,1.326,.017,.112,color,2)
   course(angle,.354,.91,1.29,.105,.269,color.darkened(.09),2)
   course(angle,.354,.91,1.29,.266,.456,color,2)
   course(angle,.389,.875,1.325,.447,.538,CAP.darkened(.022*(i%4)),2)
  else:
   sweep(angle-.18,.36,1,[Vector2(.9,.06),Vector2(1.31,.06),Vector2(1.31,.52),Vector2(.9,.52)],color,true)
 surface.index()
 surface.set_material(material)
 return surface.commit()
