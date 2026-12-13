extends RefCounted
# The double-click launcher runs without an editor import step. Exported
# projects can use Godot's imported version of the same textures.
const MAPS={
 "turf":"leafy_grass", "soil":"grass_path_3", "pavers":"cobblestone_floor_08",
 "cliff":"rock_face_03", "blocks":"castle_wall_slates",
 "planks":"weathered_planks", "bark":"bark_brown_02"
}
# A cold Potato launch uploads smaller surface maps. Bindings are restored
# on demand when the player leaves Potato. Never resize the elevation data.
static var compact="potato" in OS.get_cmdline_user_args() or "fast" in OS.get_cmdline_user_args()
static var bindings=[]
static var loaded={}
static func bind_maps(material,keys):
 for key in keys:
  for suffix in ["diff","nor_gl"]:
   var path="res://art/surfaces/%s_%s_1k.jpg"%[MAPS[key],suffix]
   bind(material,key+"_"+suffix,path)

static func bind(material,slot,path):
 bindings.append([weakref(material),slot,path])
 apply_map(material,slot,path)

static func apply_map(material,slot,path):
 var texture=loaded[path].get_ref() if loaded.has(path) else null
 if not texture:
  texture=read(path)
  loaded[path]=weakref(texture)
 material.set_shader_parameter(slot,texture)

static func quality(low):
 if compact==low: return
 compact=low
 loaded.clear()
 for i in range(bindings.size()-1,-1,-1):
  var item=bindings[i]
  var material=item[0].get_ref()
  if not material:
   bindings.remove_at(i)
   continue
  apply_map(material,item[1],item[2])

static func read(path):
 var downsample=compact and (path.ends_with(".jpg") or path.begins_with("res://art/wardrobe/"))
 var image=Image.new()
 if ResourceLoader.exists(path) and not FileAccess.file_exists(path):
  var texture=load(path)
  if not downsample: return texture
  image=texture.get_image()
  if image.is_compressed() and image.decompress()!=OK: return texture
 elif image.load(path)!=OK:
  push_error("Unavailable surface "+path)
  return null
 if downsample: image.resize(256,256,Image.INTERPOLATE_BILINEAR)
 if not path.ends_with("vale_range.png"): image.generate_mipmaps()
 return ImageTexture.create_from_image(image)
