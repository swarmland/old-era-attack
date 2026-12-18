extends RefCounted

const SLOTS={0:"arc-carbine",2:"ember-orb"}
var models={}
var finishes={}

# One set of geometry and embedded maps per world, shared by all rigs.
func model(key):
 if not models.has(key):
  models[key]=read_model(key)
 return models[key]

func read_model(key):
 var path="res://art/armory/"+key+".glb"
 if not FileAccess.file_exists(path): return null
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 if doc.append_from_file(path,state)!=OK: return null
 var root=doc.generate_scene(state)
 if not root: return null
 var nodes=root.find_children("*","MeshInstance3D",true,false)
 var mesh=nodes[0].mesh if nodes.size()==1 else null
 root.free()
 if not mesh or mesh.get_surface_count()!=1: return null
 var mat=mesh.surface_get_material(0)
 if not mat is StandardMaterial3D or not mat.albedo_texture or not mat.normal_texture or not mat.roughness_texture: return null
 return mesh

func finish(key,lineage,rune,camera_item=false):
 var id=key+str(lineage)+str(camera_item)
 if finishes.has(id): return finishes[id]
 var src=model(key).surface_get_material(0)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://render/shaders/relic.gdshader")
 mat.set_shader_parameter("pigment",src.albedo_texture)
 mat.set_shader_parameter("relief",src.normal_texture)
 mat.set_shader_parameter("alloy",src.roughness_texture)
 mat.set_shader_parameter("ember",key=="ember-orb")
 mat.set_shader_parameter("camera_item",camera_item)
 mat.set_shader_parameter("lineage",lineage)
 mat.set_shader_parameter("rune",rune)
 finishes[id]=mat
 return mat
