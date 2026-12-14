extends RefCounted

# One indexed mesh per hull and faction. UV.x weights the moving canvas.
static func build(world,b):
 var key=b.k+str(b.t)
 if not world.kit.has(key):
  world.kit[key]=bake(b.k=="warship",Color("22638c") if b.t==0 else Color("a83328"))
 return world.mesh_node(world.kit[key],world.pos(b.p))

static func panel(s,a,b,c,d,dye,wind=0.):
 s.set_color(dye)
 for p in [a,b,c,a,c,d]:
  s.set_uv(Vector2(wind,0))
  s.add_vertex(p)

static func spar(s,a,b,r,dye):
 var axis=a.direction_to(b)
 var side=axis.cross(Vector3.RIGHT if absf(axis.x)<.9 else Vector3.UP).normalized()*r
 for j in 6:
  var u=side.rotated(axis,j*TAU/6)
  var v=side.rotated(axis,(j+1)*TAU/6)
  panel(s,a+v,b+v,b+u,a+u,dye)

static func cask(s,base):
 var hoops=Color("484340")
 for i in 14:
  var a=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/14.)
  var b=Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/14.)
  var wood=Color("956039").darkened(.037*(i*3%5))
  var prev=Vector2(0,.238)
  for ring in [Vector2(.06,.26),Vector2(.09,.267),Vector2(.25,.294),Vector2(.43,.267),Vector2(.46,.26),Vector2(.52,.238)]:
   var low=base+Vector3.UP*prev.x
   var high=base+Vector3.UP*ring.x
   panel(s,low+a*prev.y,low+b*prev.y,high+b*ring.y,high+a*ring.y,hoops if ring.x-prev.x<.05 else wood)
   prev=ring
  s.set_color(Color("a8784a"))
  for tip in [Vector3.ZERO,a,b]: s.add_vertex(base+Vector3.UP*.52+tip*.238)

static func canvas(u,v):
 var swell=(1.-.44*u*u)*sin(v*PI)
 return Vector3(u*(1.54-.54*v),1.03+2.97*v+.19*u*u*(1.-v),.09+.76*swell+.053*sin(u*17.)*swell)

static func bake(armed,flag):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://mariner.gdshader")
 paint.set_shader_parameter("banner",flag)
 s.set_material(paint)
 s.set_smooth_group(-1)
 var wood=Color("693923")
 var brass=Color("cc9249")
 var rope=Color("493122")
 var last=[]
 for i in 21:
  var z=.31*i-3.1
  var w=1.17*(1.-pow(absf(z)/3.1,2.3))+.038
  var y=.39*pow(z/3.1,2.)
  var row=[]
  for side in [-1,1]:
   for pair in [[.94,.04],[.94,.32],[1.02,.32],[1.02,.23],[1.,.23],[1.,.015],[1.02,.015],[1.02,-.05],[1.,-.05],[.92,-.49],[.62,-1.02],[.06,-1.52]]:
    row.append(Vector3(side*w*pair[0],y+pair[1],z))
  if i:
   panel(s,last[0],row[0],row[12],last[12],Color("aa8056"))
   for offset in [0,12]:
    for j in 11:
     var k=j+offset
     var tint=brass if j in [1,2,5,6] else (flag if j==4 else wood)
     panel(s,last[k],last[k+1],row[k+1],row[k],tint)
    if i%3==0: spar(s,row[offset+1],row[offset+8],.046,brass)
  last=row
 spar(s,Vector3.ZERO,Vector3.UP*4.91,.078,wood)
 spar(s,Vector3(-1.16,4,0),Vector3(1.16,4,0),.055,wood)
 for side in [-1,1]:
  spar(s,Vector3(0,4.42,0),Vector3(0,.6,3.06*side),.016,rope)
  for z in [-1.,1.]:
   spar(s,Vector3(0,4.18,0),Vector3(1.1*side,.39,z),.015,rope)
  spar(s,canvas(side,0),Vector3(side,.32,-1.25),.019,rope)
  for i in 4:
   var z=i*.84-1.26
   if armed:
    spar(s,Vector3(.84*side,.46,z),Vector3(1.42*side,.49,z),.12,Color("383e46"))
   else:
    cask(s,Vector3(.7*side,.075+.04*z*z,z))
 for i in 16:
  for j in 14:
   var u=i/8.-1.
   var v=j/14.
   var tint=Color("e1d1ac")
   if j in [0,12,13] or i in [0,15]: tint=flag
   if j==1 or j==11: tint=brass
   panel(s,canvas(u,v),canvas(u+.125,v),canvas(u+.125,v+1./14.),canvas(u,v+1./14.),tint,1.)
 for i in 9:
  var a=Vector3(i*.16,4.86-i*.014,.07*sin(i))
  var b=Vector3((i+1)*.16,4.86-(i+1)*.014,.07*sin(i+1))
  panel(s,a,b,b-Vector3.UP*(.41-.04*i),a-Vector3.UP*(.45-.04*i),flag,2.)
 s.generate_normals()
 s.index()
 return s.commit()
