extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 for x in range(-80,80,8):
  var p=Vector2(x,14)
  if m.open_space(p,4.) and m.open_space(-p,4.) and m.open_space(p+Vector2(0,8),2.) and m.open_space(-p+Vector2(0,8),2.): print(p)
 print(m.u[3].p,m.u[10].p)
 quit()
