extends SceneTree
func _init():
 for role in [0,1,2]:
  var count=[4,3,4][role]
  for first in count:
   var row=[]
   for second in count:
    var outcomes=[]
    for gap in [4.,10.,18.]:
     var m=preload("res://match.gd").new()
     m.next_wave=999.
     m.shrine.opens=900.
     for id in m.u.keys():
      if id>=8:
       if m.u[id].k!="palace": m.u.erase(id)
      else:
       m.u[id].p=Vector2(-43 if id<4 else 43,25)
       m.u[id].goal=m.u[id].p
       m.humans[id]=true
     var a=m.u[role]
     var b=m.u[role+4]
     a.lineage=first
     b.lineage=second
     a.p=Vector2(-gap/2,0)
     b.p=-a.p
     m.humans.erase(role)
     m.humans.erase(role+4)
     for i in 300:
      m.tick(.05)
      if a.hp<=0 or b.hp<=0: break
     outcomes.append(roundi(a.hp-b.hp))
    row.append(outcomes)
   print(role," ",first,": ",row)
 quit()
