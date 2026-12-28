extends SceneTree
const P=preload("res://cast_profiles.gd")
func _initialize():
 var data={}
 var shader=load("res://champion.gdshader")
 print(shader.get_shader_uniform_list().size())
 for key in P.LIVERY:
  var m=ShaderMaterial.new()
  m.shader=shader
  P.dress(m,key)
  var e=P.EYES.get(key,Vector4(0,0,1,0))
  data[key]={eyes=[e.x,e.y,e.z,e.w]}
  for k in ["iris","cloth","alloy","hero","portrait","weathered","orc","freckles"]:
   var c=m.get_shader_parameter(k)
   data[key][k]=[c.r,c.g,c.b] if c is Color else c
 FileAccess.open(".tmp/cast-review/params.json",FileAccess.WRITE).store_string(JSON.stringify(data))
 quit()
