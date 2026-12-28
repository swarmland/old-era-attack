extends SceneTree
const A=preload("res://archipelago.gd")
const V=preload("res://vale.gd")
func _initialize():
 A.bake()
 print("area ",A.dry_cells)
 for poly in A.polygons:
  print("triangulated ",Geometry2D.triangulate_polygon(poly).size()==(poly.size()-2)*3)
 for track in V.Roads.TRACKS:
  for i in range(2,track.size(),2):
   var a=Vector2(track[i-2],track[i-1])
   var b=Vector2(track[i],track[i+1])
   for j in 101:
    if A.region(a.lerp(b,j*.01))<0:
     print("wet ",a," to ",b," at ",a.lerp(b,j*.01))
     break
 quit()
