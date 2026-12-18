extends SceneTree
# Regenerate after editing Landscape.summit_fragments or Arcana.surface_height.
# Bake local horizon occlusion once for both teams, independent of the sun.
const Art=preload("res://render/arcana_art.gd")
const Land=preload("res://render/landscape.gd")
const SIZE=512
const STEP=2.*Art.A.RANGE/SIZE

# Anisotropic cells follow the strike of Landscape.outcrop. Their
# boundary distance and per-plate tone share the occlusion lookup.
func joints(p:Vector2, seeds:Dictionary) -> Vector2:
 var cell=Vector2i(p.floor())
 var first=10.
 var second=10.
 var tone=0.
 for z in range(-1,2):
  for x in range(-1,2):
   var seed:Vector3=seeds[cell+Vector2i(x,z)]
   var delta=p-Vector2(seed.x,seed.y)
   var d=delta.length_squared()
   if d<first:
    second=first
    first=d
    tone=seed.z
   else: second=minf(second,d)
 return Vector2(minf(1.,(sqrt(second)-sqrt(first))*3.),tone)

func _initialize():
 var rng=RandomNumberGenerator.new()
 rng.seed=173
 var seeds={}
 for z in range(-64,65):
  for x in range(-64,65):
   seeds[Vector2i(x,z)]=Vector3(x+rng.randf(),z+rng.randf(),rng.randf())

 var bank=Art.new()
 bank.fragments=Land.new().summit_fragments()
 bank.index_fragments()
 bank.crowns=[{summit={p=Vector2.ZERO}}]
 bank.show_fragments=true
 var depths=PackedFloat32Array()
 depths.resize(SIZE*SIZE)
 for z in SIZE:
  for x in SIZE:
   var p=(Vector2(x,z)+Vector2.ONE*(.5-SIZE*.5))*STEP
   depths[z*SIZE+x]=bank.support(p)-bank.height(p)
 var map=Image.create(SIZE,SIZE,false,Image.FORMAT_RGBA8)
 for z in SIZE:
  for x in SIZE:
   var i=z*SIZE+x
   var cover=0.
   for direction in [1,SIZE,SIZE+1,SIZE-1,-1,-SIZE,-SIZE-1,1-SIZE]:
    var horizon=0.
    for stride in [1,2,4,8,14]:
     var j=i+direction*stride
     if j<0 or j>=depths.size() or absi(j%SIZE-x)>stride: continue
     var gap=depths[j]-depths[i]-.003
     var dist=stride*STEP*(1.414 if absi(direction)!=1 and absi(direction)!=SIZE else 1.)
     horizon=maxf(horizon,gap/dist)
    cover+=horizon/sqrt(1.+horizon*horizon)
   var light=clampf(1.-cover*.29,.23,1.)
   var pos=(Vector2(x,z)-Vector2.ONE*(SIZE*.5-.5))*STEP
   var uv=pos.rotated(-.516)*Vector2(1.24,3.25)
   uv.y+=.31*sin(uv.x*1.6)+.07*sin(uv.x*8.+uv.y)
   var cut=joints(uv,seeds)
   # Store half a metre of relief in alpha for body shadows and roots.
   map.set_pixel(x,z,Color(light,cut.x,cut.y,clampf(2.*depths[i],0.,1.)))
 quit(map.save_png("res://art/surfaces/ledge.png"))
