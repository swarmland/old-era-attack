extends "res://fight_times.gd"
func _initialize():
 for late in [false,true]:
  for lineup in [[0,1],[1,0]]:
   print(late,lineup,fight([0],[0],0,late,lineup))
 quit()
