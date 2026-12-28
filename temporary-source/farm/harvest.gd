extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 var history=[0,0]
 for i in 90000:
  m.tick(.05)
  m.effects.clear()
  for t in 2:
   var f=m.crowns[t].fort
   if history[t]!=f.picks.size() or i%12000==0:
    print(int(m.clock)," team ",t," choices ",f.picks," held ",f.held," bank ",m.banks[t]," food ",m.crowns[t].town.food," losses ",m.crowns[t].town.losses," deliveries ",m.crowns[t].town.delivered)
    history[t]=f.picks.size()
  if m.winner>=0: break
 print("Winner ",m.winner," at ",m.clock)
 quit()
