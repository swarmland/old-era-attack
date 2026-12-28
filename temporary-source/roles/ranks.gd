extends SceneTree
func _initialize():
 for i in 4:
  var m=preload("res://match.gd").new()
  var a=m.u[0]
  a.lineage=i
  m.command(0,m.Progress.bot_talent(a),a.p)
  a.gold=3000
  for j in 29:
   m.reward(a,0,100)
   m.equip_bot(a)
  print(i," ",a.ranks," ",a.cap," ",a.power)
 quit()
