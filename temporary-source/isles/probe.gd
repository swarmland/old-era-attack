extends SceneTree
const A=preload("res://archipelago.gd")
func _initialize():
 A.bake()
 print(A.dry_cells," dry ",A.dry_cells/(204.*118.))
 for s in A.SPANS:
  var a=Vector2(s[2],s[3])
  var b=Vector2(s[4],s[5])
  var regions=[]
  for i in 101:
   var z=A.region(a.lerp(b,i*.01))
   if not regions.has(z): regions.append(z)
  print(s," ",regions)
 A.surface.save_png("res://.tmp/isles/land.png")
 quit()
