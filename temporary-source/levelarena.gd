extends SceneTree
const Arena=preload("res://fight_times.gd")
func _init():
 for role in [0,2]:
  for hero in 4:
   for enemy in 4:
    for side in 2:
     var duel=Arena.fight([0],[role],0,true,[hero,enemy],[30,5]) if side==0 else Arena.fight([role],[0],0,true,[enemy,hero],[5,30])
     print("DUEL ",role," ",hero," ",enemy," ",side," ",duel[2]==side," ",snapped(duel[1],.01))
 quit()
