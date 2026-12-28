extends RefCounted

# Roof lanterns sit on the permanent wall intersections. No collision or
# targeting nodes. Keep the breakable gate and its sightlines clear.
const STONE=Color(.79,.72,.63,.4)
const SLATE=Color(.18,.27,.34,.66)
const BRASS=Color(.85,.56,.24,.2)
const IRON=Color(.16,.19,.21,.8)
const GLASS=Color(1.,.73,.34,.94)
const QUAD=[0,1,2,0,2,3]
const FACE=[0,2,1,0,3,2]
var rng=RandomNumberGenerator.new()
var roofs=SurfaceTool.new()
var vines=SurfaceTool.new()

func build(world,side):
 rng.seed=173 if side<0 else 619
 roofs.begin(Mesh.PRIMITIVE_TRIANGLES)
 roofs.set_material(world.kit.curtain2.surface_get_material(0))
 vines.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Ivy is batched in city coordinates. Mark its stems as fixed to the wall.
 vines.set_uv2(Vector2.RIGHT)
 vines.set_material(world.kit.tree2.surface_get_material(0))
 for sign_z in [-1.,1.]:
  for x in [74.,98.]:
   lantern(Vector3(x*side,0,9.*sign_z))
   var out=Vector3.RIGHT*side*signf(x-86.)
   ivy(Vector3(x*side,0,6.*sign_z),out,Vector3.BACK)
  for x in [77.,83.,89.,95.]:
   var base=Vector3(x*side,0,9.*sign_z)
   ivy(base,Vector3.BACK*sign_z,Vector3.RIGHT)
   for end in [-1.,1.]:
    arcade(base+Vector3.RIGHT*end*1.71,Vector3.FORWARD*sign_z)
   if rng.randf()<.55:
    var stem=base-Vector3.BACK*sign_z*1.09+Vector3.UP*3.78
    stem+=Vector3.RIGHT*rng.randf_range(-2.5,2.5)
    spill(stem,Vector3.FORWARD*sign_z,Vector3.RIGHT,rng.randf_range(.69,2.83))
 var trim=world.mesh_node(roofs.commit(),-world.Isles.CITY_SHIFT*side)
 trim.visibility_range_end=145.
 var leaves=world.mesh_node(vines.commit(),-world.Isles.CITY_SHIFT*side,world.extras)
 leaves.visibility_range_end=70.
 leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# The blind arches face into the courtyard and project no farther than
# the existing footing. The dark reveal and glass sit behind the masonry.
func face(a,b,c,d,color):
 var points=[a,b,c,d]
 roofs.set_color(color)
 roofs.set_normal((b-a).cross(c-a).normalized())
 for index in ([0,2,1] if d==a else FACE): roofs.add_vertex(points[index])

func course(a,b,c,d,out,depth,color):
 var inset=out*depth
 face(a,b,c,d,color)
 face(a,a-inset,b-inset,b,color.darkened(.12))
 face(c,c-inset,d-inset,d,color.darkened(.19))
 face(b,b-inset,c-inset,c,color)
 face(d,d-inset,a-inset,a,color)

func arcade(base,out):
 var up=Vector3.UP
 var right=up.cross(out)
 var center=base+out*1.09
 var dark=Color(.28,.247,.217,.4)
 var origin=center+up*2.02
 var recess=origin-out*.28
 # Vary the shuttered bays without consuming the ivy random stream.
 var closed=sin(base.x*3.7+base.z*1.9)>.36
 var sill=recess+out*.085-up*1.21
 var half=right*.465
 face(sill-half,sill+half,recess+half+out*.085,recess-half+out*.085,dark)
 for i in 6:
  var x=(i-2.5)*.148
  var foot=sill+right*x+out*.017
  var top=foot+up*(1.21+sqrt(.195-x*x))
  var w=right*(.069 if closed else .074)
  var oak=Color(.41,.235,.137,.6).darkened(.06*(i%3))
  face(foot-w,foot+w,top+w,top-w,oak if closed else Color(1.,.73,.34,.925))
 for h in [.22,.97]:
  var rail=sill+up*h+out*.056
  var bar=up*(.044 if closed else .016)
  course(rail-half-bar,rail+half-bar,rail+half+bar,rail-half+bar,out,.04,IRON)
 var mullion=right*(.014 if closed else .041)
 var post=sill+out*.065
 course(post-mullion,post+mullion,post+mullion+up*1.65,post-mullion+up*1.65,out,.05,IRON if closed else STONE)
 var ledge=sill+out*.23
 var lip=right*.537
 course(ledge-lip-up*.136,ledge+lip-up*.136,ledge+lip,ledge-lip,out,.31,STONE)
 for i in 9:
  var a=PI*i/9.
  var b=PI*(i+1)/9.
  var u=right*cos(a)+up*sin(a)
  var v=right*cos(b)+up*sin(b)
  var keystone=i==4
  var r=.84 if keystone else .74
  var t=.41 if keystone else .48
  face(recess,recess+u*.51,recess+v*.51,recess,dark)
  course(origin+u*t,origin+u*r,origin+v*r,origin+v*t,out,.31,STONE.darkened(.038*(i%3)))
 for sign_x in [-1.,1.]:
  var pier=center+right*(.609*sign_x)
  for interval in [[.44,1.86,.117],[1.86,2.02,.177],[.05,.44,.19]]:
   var w=right*interval[2]
   var a=pier+up*interval[0]+out*(interval[2]-.11)
   var b=a+up*(interval[1]-interval[0])
   course(a-w,a+w,b+w,b,out,.39,STONE if interval[0]>=1. else STONE.darkened(.16))

func band(center,y,r,top,r2,color,panels=false):
 for i in 8:
  var a=TAU*(i-.5)/8.
  var left=Vector3(cos(a),0,sin(a))
  var right=left.rotated(Vector3.UP,-TAU/8.)
  var points=[left*r+Vector3.UP*y,left*r2+Vector3.UP*top,right*r2+Vector3.UP*top,right*r+Vector3.UP*y]
  var normal=(points[1]-points[0]).cross(points[2]-points[0]).normalized()
  roofs.set_normal(normal)
  roofs.set_color(color if not panels or i%2 else GLASS)
  for j in FACE: roofs.add_vertex(center+points[j])

func lantern(center):
 # Battered foot, projecting string courses and a flared corbel table.
 # Stay within the existing buttresses. All four turrets share one draw.
 var granite=Color(.57,.52,.46,.4)
 band(center,-.24,1.57,.59,1.49,granite)
 band(center,.59,1.49,.83,1.34,STONE)
 band(center,.83,1.34,.96,1.34,granite)
 band(center,.96,1.34,1.03,1.24,STONE)
 band(center,1.03,1.24,3.18,1.21,STONE)
 band(center,3.18,1.21,3.31,1.39,granite)
 band(center,3.31,1.39,3.42,1.39,STONE)
 band(center,3.42,1.39,3.68,1.51,granite)
 band(center,3.68,1.51,3.89,1.51,STONE)
 band(center,3.89,1.51,4.06,1.34,STONE)
 band(center,4.06,1.34,4.16,1.34,granite)
 band(center,4.16,1.34,4.16,1.03,STONE)
 band(center,4.16,1.03,4.98,1.03,STONE)
 band(center,4.98,1.03,5.13,1.21,BRASS)
 band(center,5.13,1.21,5.24,1.21,IRON)
 band(center,5.24,1.21,5.24,1.35,IRON)
 band(center,5.24,1.35,5.68,.68,SLATE)
 band(center,5.68,.68,5.78,.62,BRASS)
 band(center,5.78,.62,5.78,.52,BRASS)
 band(center,5.78,.52,6.31,.52,IRON,true)
 band(center,6.02,.54,6.06,.54,BRASS)
 band(center,6.31,.52,6.31,.73,IRON)
 band(center,6.31,.73,6.39,.73,BRASS)
 band(center,6.39,.73,6.39,.78,IRON)
 band(center,6.39,.78,6.84,.38,SLATE)
 band(center,6.84,.38,7.57,.081,SLATE)
 band(center,7.57,.14,7.74,.14,BRASS)
 band(center,7.74,.14,8.23,.002,BRASS)

func ivy(base,out,across):
 for edge in [-1.,1.]:
  if rng.randf()<.36: continue
  var origin=base+out*1.04+across*edge*rng.randf_range(1.4,2.66)+Vector3.UP*3.97
  var length=rng.randf_range(.94,3.41)
  for i in rng.randi_range(3,6):
   var foot=origin+across*rng.randf_range(-.46,.46)+out*rng.randf_range(.02,.21)
   spill(foot,out,across,length*rng.randf_range(.38,1.14))

func spill(start,out,across,drop):
 var tip=start
 var steps=ceili(drop/.41)
 for i in steps:
  var reach=across*rng.randf_range(-.22,.22)-Vector3.UP*drop/steps
  var w=across*rng.randf_range(.32,.58)
  var leaf=reach*1.89+out*rng.randf_range(.04,.32)
  w+=out*rng.randf_range(-.24,.24)
  var tone=Color("24482a").lerp(Color("98a947"),rng.randf_range(.09,.73))
  vines.set_color(tone)
  vines.set_normal((out+Vector3.UP*.5).normalized())
  for j in (QUAD if across.cross(Vector3.DOWN).dot(out)<0 else FACE):
   vines.set_uv([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN][j])
   vines.add_vertex(tip+[-w,w,w+leaf,-w+leaf][j])
  tip+=reach
