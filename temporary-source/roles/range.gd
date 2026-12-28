extends SceneTree
const A=preload("res://fight_times.gd")
func _initialize():
 for t in [15,20,25]:
  for i in 4:
   for j in 3:
    for side in 2:
     var result=A.fight([side],[1-side],0,true,[i,j] if side==0 else [j,i],[30,30],3000,48.,3,t)
     print("PAIR ",t," 01 3 ",i," ",j," ",side," ",result[2]^side," ",roundi(result[1]))
 quit()
