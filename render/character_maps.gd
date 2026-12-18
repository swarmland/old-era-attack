extends RefCounted

# Shared ImageTextures survive every costume change. Keep only the location
# of each original PNG/JPEG for a later promotion, not a second full atlas.
var entries=[]
var pending=[]
var task=-1
var job
var compact=false
const SMALL=512
const CROWD=["soldier","archer","guard","villager","horse","lionguard","sunforge","dawnwatch"]

static func prepare(image,limit,normal):
 if image.has_mipmaps(): image.clear_mipmaps()
 while image.get_width()>=limit*2 and image.get_height()>1: image.shrink_x2()
 if image.get_width()>limit:
  image.resize(limit,maxi(1,roundi(float(image.get_height())*limit/image.get_width())),Image.INTERPOLATE_BILINEAR)
 image.generate_mipmaps(normal)
 return image

func register(state,model):
 var path="res://art/champions/"+model+".glb"
 var file=FileAccess.open(path,FileAccess.READ)
 if not file or file.get_32()!=0x46546c67: return
 file.seek(12)
 var start=28+file.get_32() # Header, JSON and the BIN chunk header.
 var normals=[]
 for material in state.get_materials():
  if material and material.normal_texture: normals.append(material.normal_texture)
 var textures=state.get_images()
 for i in textures.size():
  var tex=textures[i]
  if not tex is ImageTexture or i>=state.json.images.size(): continue
  var info=state.json.images[i]
  if not info.has("bufferView") or info.get("mimeType","") not in ["image/png","image/jpeg"]: continue
  var view=state.json.bufferViews[int(info.bufferView)]
  var offset=start+int(view.get("byteOffset",0))
  var length=int(view.byteLength)
  if int(view.buffer)!=0 or offset+length>file.get_length(): continue
  var limit=mini(tex.get_width(),1024) if model in CROWD else tex.get_width()
  var item={texture=tex,normal=tex in normals,limit=limit,path=path,offset=offset,
   length=length,png=info.mimeType=="image/png",image=null}
  tex.set_image(prepare(tex.get_image(),SMALL if compact else limit,item.normal))
  entries.append(item)

# Decode only on explicit quality changes. Keep CPU work off the render
# thread and bound transient memory to one texture regardless of roster.
static func decode(item,limit):
 var file=FileAccess.open(item.path,FileAccess.READ)
 if not file: return
 file.seek(item.offset)
 var data=file.get_buffer(item.length)
 var image=Image.new()
 var error=image.load_png_from_buffer(data) if item.png else image.load_jpg_from_buffer(data)
 if error==OK: item.image=prepare(image,limit,item.normal)

func target(item):
 return mini(SMALL,item.limit) if compact else item.limit

func quality(low):
 if low==compact: return
 compact=low
 pending=entries.duplicate()
 pump()

func pump():
 if task>=0:
  if not WorkerThreadPool.is_task_completed(task): return
  WorkerThreadPool.wait_for_task_completion(task)
  task=-1
  if not job.image: push_error("Unable to restore "+job.path)
  elif job.image.get_width()==target(job): job.texture.set_image(job.image)
  job.image=null
  job=null
 while not pending.is_empty():
  job=pending.pop_back()
  if job.texture.get_width()==target(job): continue
  task=WorkerThreadPool.add_task(decode.bind(job,target(job)))
  break

func close():
 if task>=0:
  WorkerThreadPool.wait_for_task_completion(task)
  task=-1
 job=null
 pending.clear()
 entries.clear()
