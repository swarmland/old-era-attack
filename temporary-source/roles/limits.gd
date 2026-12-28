extends SceneTree
func _initialize():
 var arena=preload("res://test_king_army.gd").new()
 for setup in [[0,35,14.],[0,45,14.],[0,55,14.]]:
  var wins=0
  var n=0
  for i in arena.Match.Loadouts.count(setup[0]):
   for race in 3:
    for drill in [true,false]:
     var r=arena.duel(setup[0],i,race,"field",setup[2],drill,arena.Match.Cmd.Invest.ENGINES,setup[1])
     n+=1
     if r.hp>0 and r.survivors==0: wins+=1
  print(setup," ",wins,"/",n)
 arena.free()
 quit()
