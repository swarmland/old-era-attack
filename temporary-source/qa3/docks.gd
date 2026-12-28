extends SceneTree
const M=preload("res://match.gd")
func _initialize():
 var m=M.new()
 var navy=m.navy
 navy.chart()
 for p in [Vector2(-570,414),Vector2(570,-414),Vector2(570,414),Vector2(-500,-390),Vector2(-462,-306)]:
  var anchors=[]
  for i in 6:
   anchors.append(Vector2(navy.destination(p+Vector2.from_angle(i*2.4)*sqrt(i)*6.,anchors))*navy.CELL)
  print(p," ",anchors)
 quit()
