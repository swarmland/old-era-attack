extends SceneTree
func _initialize():
 var slope=preload("res://arcana_art.gd").new()
 var landscape=preload("res://landscape.gd").new()
 slope.fragments=landscape.summit_fragments()
 slope.crowns=[{summit={p=Vector2.ZERO}}]
 slope.show_fragments=true
 var start=Time.get_ticks_usec()
 slope.index_fragments()
 print("Build ms ",(Time.get_ticks_usec()-start)*.001)
 var high=0.
 var count=0
 var at=Vector2.ZERO
 start=Time.get_ticks_usec()
 for x in 201:
  for z in 201:
   var p=Vector2(x-100,z-100)*.1
   var h=slope.support(p)-slope.height(p)
   if h>.02: count+=1
   if h>high:
    high=h
    at=p
 print("grid count ",count," peak ",high," at ",at," query pair us ",(Time.get_ticks_usec()-start)/40401.)
 quit()
