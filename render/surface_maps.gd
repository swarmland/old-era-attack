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
const BAKES=["sward.png","shingle.png","ashlar.png","limestone.png","carapace.png","swell.png"]
# The Compatibility renderer reserves some of the Mac's 16 fragment
# samplers for lighting. Keep equal-sized maps in shared array layers.
const GROUND_NORMALS=[
 "res://art/surfaces/grass_path_3_nor_gl_1k.jpg",
 "res://art/surfaces/leafy_grass_nor_gl_1k.jpg",
 "res://art/surfaces/cobblestone_floor_08_nor_gl_1k.jpg"
]
const WARDROBE=[
 "res://art/wardrobe/materials.png",
 "res://art/wardrobe/veterans.png",
 "res://art/wardrobe/court.png",
 "res://art/wardrobe/faces.png"
]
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
  texture=read_layers(path) if path is Array else read(path)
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

static func read_layers(paths):
 var images:Array[Image]=[]
 for path in paths:
  var image=read(path,true)
  if not image: return null
  image.convert(Image.FORMAT_RGBA8)
  images.append(image)
 var layers=Texture2DArray.new()
 if layers.create_from_images(images)!=OK:
  push_error("Cannot build texture array from "+str(paths))
  return null
 return layers

static func read(path,as_image=false):
 # Potato uses the inexpensive RG masks without decoding the Cycles bakes.
 if compact and path.ends_with("/broadleaf.png"): return preload("res://render/leaf_spray.gd").make()
 if compact and path.ends_with("/needles.png"): return preload("res://render/spruce.gd").needles()
 var field=path.get_file() in ["watershed.png","cirque.png"]
 var downsample=compact and (field or path.get_file() in BAKES or path.ends_with(".jpg") or path.begins_with("res://art/wardrobe/"))
 var image=Image.new()
 if ResourceLoader.exists(path) and not FileAccess.file_exists(path):
  var texture=load(path)
  if not downsample and not as_image: return texture
  image=texture.get_image()
  if image.is_compressed() and image.decompress()!=OK: return null if as_image else texture
 elif image.load(path)!=OK:
  push_error("Unavailable surface "+path)
  return null
 if downsample:
  if field: image.resize(image.get_width()/4,image.get_height()/4,Image.INTERPOLATE_BILINEAR)
  else: image.resize(256,256,Image.INTERPOLATE_BILINEAR)
 if not path.ends_with("vale_range.png"): image.generate_mipmaps()
 return image if as_image else ImageTexture.create_from_image(image)
