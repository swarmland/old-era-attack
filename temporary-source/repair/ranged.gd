extends SceneTree
const F=preload("res://fight_times.gd")
func _initialize():
 for role in [1,2]:
  for gap in [20.,28.]:
   for side in 2:
    for i in 4:
     for j in F.Match.Loadouts.count(role):
      var order=[0,role] if side==0 else [role,0]
      var team=[i,j] if side==0 else [j,i]
      var r=F.fight([order[0]],[order[1]],0,true,team,[10,10],400,gap,0,20.)
      print("RESULT ",role," ",gap," ",side," ",i," ",j," ",r[1]," ",-1 if r[2]<0 else r[2]^side)
 quit()
