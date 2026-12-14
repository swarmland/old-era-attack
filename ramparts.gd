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
 rng.seed=173
 roofs.begin(Mesh.PRIMITIVE_TRIANGLES)
 roofs.set_material(world.kit.curtain2.surface_get_material(0))
 vines.begin(Mesh.PRIMITIVE_TRIANGLES)
 vines.set_material(world.kit.tree2.surface_get_material(0))
 for sign_z in [-1.,1.]:
  for x in [74.,98.]:
   lantern(Vector3(x*side,0,9.*sign_z))
   var out=Vector3.RIGHT*side*signf(x-86.)
   ivy(Vector3(x*side,0,6.*sign_z),out,Vector3.BACK)
  for x in [77.,83.,89.,95.]:
   var base=Vector3(x*side,0,9.*sign_z)
   ivy(base,Vector3.BACK*sign_z,Vector3.RIGHT)
   spill(base-Vector3.BACK*sign_z*1.09+Vector3.UP*3.78+Vector3.RIGHT*rng.randf_range(1.3,2.55),Vector3.FORWARD*sign_z,Vector3.RIGHT,1.7)
 var trim=world.mesh_node(roofs.commit(),-world.Isles.CITY_SHIFT*side)
 trim.visibility_range_end=145.
 var leaves=world.mesh_node(vines.commit(),-world.Isles.CITY_SHIFT*side,world.extras)
 leaves.visibility_range_end=70.
 leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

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
 band(center,3.66,1.03,4.98,1.03,STONE)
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
  var origin=base+out*1.04+across*edge*rng.randf_range(2.28,2.64)+Vector3.UP*3.97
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
