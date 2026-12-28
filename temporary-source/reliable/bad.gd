extends SceneTree
const Match=preload("res://match.gd")
const Snapshot=preload("res://snapshot.gd")
func _initialize():
 for kind in ["missing unit position","missing cooldown","malformed rally","incomplete event"]:
  var state=bytes_to_var(Snapshot.encode(Match.new(),[]))
  var orders={}
  match kind:
   "missing unit position": state[0][8].erase("p")
   "missing cooldown": state[0][0].cd=[]
   "malformed rally": orders[0]={}
   "incomplete event": state[9]=[[]]
  print(kind," accepted=",Snapshot.install(Match.new(),state,0,orders))
 quit()
