extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 for x in [55,65,75,85,95,105,115]:
  for t in [-1,1]:
   var p=Vector2(x,0)*t
   print(p,m.open_space(p,6.),m.Vale.Isles.region(p))
 quit()
