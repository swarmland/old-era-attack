extends RefCounted

# Shared understorey around the roots of harvestable trees. Child meshes
# disappear with the tree, including when it is hidden by the wizard camera.
const Flowers=preload("res://render/blossoms.gd")
var rng=RandomNumberGenerator.new()
var surface=SurfaceTool.new()

func leaf(a,b,c,tint):
 for point in [a,b,c]:
  surface.set_color(tint)
  surface.add_vertex(point)

func build(paint,autumn):
 rng.seed=8401 if autumn else 7356
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(paint)
 var up=Vector3.UP
 var russet=Color("bf6128") if autumn else Color("876133")
 # Folded leaf litter, clustered toward the base but scattered downwind.
 for i in 195:
  var dir=Vector3.RIGHT.rotated(up,rng.randf_range(0,TAU))
  var root=dir*(.36+1.94*pow(rng.randf(),1.7))+Vector3(.16,.013,0)
  var tip=dir.rotated(up,i*2.4)*rng.randf_range(.094,.24)
  var side=tip.cross(up)*rng.randf_range(.26,.41)
  var crease=root+tip*.44+up*rng.randf_range(.012,.044)
  var tint=russet.lerp(Color("e5b44d"),rng.randf()*.71).darkened(rng.randf()*.57)
  for sign_side in [-1,1]:
   var edge=root+tip*.42+side*sign_side
   leaf(root,edge,crease,tint.darkened(.26))
   leaf(crease,edge,root+tip,tint)
 # Rosettes of arched, folded leaves with pronounced central ribs.
 for i in 23:
  var dir=Vector3.RIGHT.rotated(up,2.4*i)
  var origin=dir*rng.randf_range(.57,1.91)
  var size=rng.randf_range(.14,.49)
  var hue=Color("48632c").lerp(Color("b4aa45"),rng.randf()*.62)
  for j in 9:
   var axis=dir.rotated(up,2.4*j)
   var width=axis.cross(up)*size*rng.randf_range(.066,.19)
   var end=origin+(axis*rng.randf_range(.49,1.04)+up*rng.randf_range(.21,.8))*size
   var mid=origin.lerp(end,.51)+up*size*.32
   for sign_side in [-1,1]:
    var wing=mid+width*sign_side-up*.034
    var lit=hue.lightened(.09) if sign_side>0 else hue
    leaf(origin,wing,mid,lit.darkened(.22))
    leaf(mid,wing,end,lit)
  if i%4==0:
   var head=origin+up*size*1.11
   Flowers.strip(surface,origin,dir*.009,head,dir*.005,Color("364620"),hue)
   Flowers.flower(surface,head,.066,Color("eeeaca"),i)
 surface.index()
 return surface.commit()
