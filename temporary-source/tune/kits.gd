extends SceneTree
func _init():
 for budget in [400,2400]:
  var m=preload("res://match.gd").new()
  for a in [m.u[0],m.u[1],m.u[2]]:
   a.gold=budget
   for i in (9 if budget==400 else 29):
    m.reward(a,0,100)
    m.equip_bot(a)
   for i in (2 if budget==400 else 10): m.equip_bot(a)
   print(a.k," cap ",a.cap," power ",a.power," items ",a.items," tuning ",a.get("tuning")," gold ",a.gold)
 quit()
