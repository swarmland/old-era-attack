extends SceneTree
func _initialize():
 var old=load("res://.tmp/real/before342/formation.gd").new()
 var separate=load("res://.tmp/real/final346/formation.gd").new()
 var current=preload("res://formation.gd").new()
 var troops=[]
 for i in 32:
  var point=Vector2((i%4-1.5)*2.4,(i/4-3.5)*1.87)
  troops.append({p=point,k="cavalry",t=0,hp=100.})
 var forward=Vector2(1.,-2.).normalized()
 var hills=[{summit={p=Vector2.ZERO}}]
 for group in [old,separate,current]:
  group.index_saddles(troops,0,null,hills)
  var times=[]
  var total=Vector2.ZERO
  for j in 55:
   var start=Time.get_ticks_usec()
   for b in troops:
    if group==current: total+=group.file_room(b.p,forward,true,[],0.)
    else:
     total+=group.file_room(b.p,forward,true)
     if group==separate: total+=group.turning_room(b.p,forward,0.)
   if j>4: times.append(Time.get_ticks_usec()-start)
  times.sort()
  print("32 riders on diagonal, median / p90 us ",times[25]," / ",times[45]," baseline ",group==old," combined ",group==current," total ",total)
 quit()
