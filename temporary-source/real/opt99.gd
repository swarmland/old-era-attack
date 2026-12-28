extends SceneTree
const Battle=preload("res://battle_hud.gd")
const Prior=preload("res://.tmp/real/battle_before99.gd")
func _initialize():
 var hud={size=Vector2(1440.,900.),troop_bar_cells={}}
 for count in [16,64,160,320]:
  for spread in [1.,.4,.05]:
   var anchors=PackedVector2Array()
   for i in count:
    anchors.append(Vector2(720.,450.)+Vector2((i%16-8)*33.,(i/16-10)*21.)*spread)
   var before={size=hud.size,troop_bar_cells={}}
   hud.troop_bar_cells.clear()
   for at in anchors:
    var old=Prior.troop_bar_anchor(before,at,26.)
    var current=Battle.troop_bar_anchor(hud,at,26.)
    assert(current==old)
   assert(before.troop_bar_cells==hud.troop_bar_cells)
   var times=[]
   for i in 160:
    var start=Time.get_ticks_usec()
    hud.troop_bar_cells.clear()
    for at in anchors: Battle.troop_bar_anchor(hud,at,26.)
    times.append(Time.get_ticks_usec()-start)
   times.sort()
   print("Bars ",count," spread ",spread," placed ",hud.troop_bar_cells.size()," median_us ",times[80]," p95_us ",times[151])
 quit()
