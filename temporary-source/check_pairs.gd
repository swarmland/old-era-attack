extends "res://balance.gd"
func _initialize():
 for mode in [false,true]:
  var pairs=control_pairs(mode)
  for pair in pairs: print("PAIR ",JSON.stringify(pair))
 quit()
