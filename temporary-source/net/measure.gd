extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 for n in [0,260]:
  for i in n: m.spawn("soldier",i%2,Vector2(i%12,i/12))
  for i in 12: m.tick(.05)
  var data=preload("res://snapshot.gd").encode(m,[])
  for mode in [FileAccess.COMPRESSION_FASTLZ,FileAccess.COMPRESSION_ZSTD]:
   var start=Time.get_ticks_usec()
   var size=0
   for i in 50: size=data.compress(mode).size()
   print(n," units + opening, mode ",mode," raw ",data.size()," compressed ",size," usec ",(Time.get_ticks_usec()-start)/50)
 quit()
