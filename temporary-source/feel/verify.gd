extends SceneTree
func _initialize():
 for path in ["construction","lingering","pasture","daylight"]:
  var shader=load("res://"+path+".gdshader")
  print(path," ",shader.get_shader_uniform_list().size())
 quit()
