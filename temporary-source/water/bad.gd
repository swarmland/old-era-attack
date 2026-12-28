extends SceneTree
func _initialize():
 var s=Shader.new()
 s.code="shader_type spatial;uniform float xx; void fragment(){float a=NOT_VALID;}"
 print(s.get_shader_uniform_list())
 quit()
