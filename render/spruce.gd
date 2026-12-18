extends RefCounted
const Pen=preload("res://render/leaf_spray.gd")
# Whorls of drooping boughs. A whole tree (wood and needles) is one draw.
var rng=RandomNumberGenerator.new()
var surf=SurfaceTool.new()

func wood(a,b,r,t,n):
 var axis=a.direction_to(b)
 var right=axis.cross(Vector3.BACK).normalized()
 surf.set_uv(Vector2(-1,-1))
 surf.set_color(Color("5a4333"))
 for i in n:
  var side=right.rotated(axis,TAU*i/n)
  var next=right.rotated(axis,TAU*(i+1)/n)
  for v in [0,1,2,2,1,3]:
   var normal=side if v<2 else next
   surf.set_normal(normal)
   surf.add_vertex(b+normal*t if v%2 else a+normal*r)

func fan(root,tip,width,tint,folded=true):
 # Arc along the stem and droop on either side of the central rib.
 var axis=tip-root
 var side=width.normalized()
 var normal=axis.cross(width).normalized()
 if normal.y<0: normal=-normal
 var sections=2 if folded else 1
 var sag=width.length()*.52 if folded else 0.
 for i in 2:
  for section in sections:
   for j in [0,1,2,2,1,3]:
    var t=(i+j%2)*.5
    var across=(section+(1 if j>1 else 0))*2./sections-1.
    var lift=sin(t*PI)
    var p=root+axis*t-Vector3.UP*(.093*lift+sag*absf(across)*(.35+.65*lift))
    surf.set_color(tint.darkened(.19*(1.-t)))
    surf.set_uv(Vector2(.5+across*.5,t))
    surf.set_normal((normal+side*across*.54+Vector3.UP*.31).normalized())
    surf.add_vertex(p+width*across*(.63+.36*lift+.11*t))

func grow(shader,seed_value,distant=false):
 rng.seed=seed_value
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(shader)
 var height=rng.randf_range(7.8,10.4)
 var up=Vector3.UP
 wood(-up*.1,up*.6,.43,.245,11)
 wood(up*.58,up*height,.25,.025,11)
 for i in 7:
  wood(up*.45,Vector3.RIGHT.rotated(up,i*2.4)*.89-up*.04,.175,.053,6)
 var layers=39 if distant else 112
 for i in layers:
  var t=float(i)/layers
  var dir=Vector3.RIGHT.rotated(up,i*2.4+rng.randf_range(-.25,.25))
  var side=dir.cross(up)
  var root=up*(1.78+(height-2.)*t)
  var radius=(.27+2.15*pow(1.-t,.72))*rng.randf_range(.64,1.14)
  var elbow=root+(dir-up*(.29-t*.52))*radius*.64
  var tip=elbow+(dir+up*(.22+t*.41))*radius*.38
  var tint=Color("203e31").lerp(Color("769048"),.13+t*.42+rng.randf_range(-.11,.16))
  if not distant: wood(root,elbow,.067*(1.-t*.75),.019,4)
  fan(root,tip,side*radius*(.57 if distant else .205),tint,not distant)
  if distant:
   fan(root,tip+up*.11,up*radius*.28,tint,false)
   continue
  for j in 6:
   var sign_side=1. if j%2 else -1.
   var start=root.lerp(elbow,.23+j*.142)
   var end=start+(side*sign_side*(.36-.019*j)+dir*.29-up*rng.randf_range(.12,.45))*radius
   fan(start,end,(dir*.141-side*sign_side*.086+up*.035)*radius,tint.lightened(.019*j))
 fan(up*(height-.65),up*(height+.47),Vector3.RIGHT*.32,Color("678250"))
 fan(up*(height-.65),up*(height+.47),Vector3.BACK*.32,Color("678250"))
 surf.index()
 return surf.commit()

static func needles():
 var im=Image.create(256,256,false,Image.FORMAT_RG8)
 var random=RandomNumberGenerator.new()
 random.seed=785
 Pen.stroke(im,Vector2(128,0),Vector2(128,245),3.,.31)
 for i in 31:
  var start=Vector2(128,6+i*7.55)
  var side=1 if i%2 else -1
  var end=start+Vector2(side*random.randf_range(49.,104.)*(1.-i*.024),random.randf_range(23.,56.))
  Pen.stroke(im,start,end,1.8,.32)
  for j in 32:
   var a=start.lerp(end,j/32.)
   var b=a+Vector2(side*random.randf_range(5.,22.),random.randf_range(-7.,20.))
   Pen.stroke(im,a,b,random.randf_range(1.05,2.51),random.randf_range(.33,.82),true)
 im.generate_mipmaps()
 return ImageTexture.create_from_image(im)
