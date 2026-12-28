extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var hall=load("res://.tmp/mix/hud.gd").new()
 root.add_child(hall)
 hall.size=Vector2(1440,900)
 var g=load("res://game.gd").new()
 g.address=LineEdit.new()
 g.sound=load("res://sound.gd").new()
 g.choices.resize(4)
 hall.game=g
 g.pick=0
 hall.menu()
 var file=FileAccess.open("res://.tmp/mix/hall.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(hall.commands))
 file.close()
 g.hud=hall
 for role in 4:
  g.me=role
  var a=g.sim.u[role]
  hall.commands.clear()
  if role==2:
   a.mana=36.
   a.hp=a.cap*.68
   g.sim.u[0].hp=g.sim.u[0].cap*.21
  if role in [0,2]:
   a.level=9
   a.xp=64
   a.ranks=[3,2,3,1]
   a.points=0
  if role==3: hall.tools.page=hall.tools.TRAIN
  hall.Field.header(hall,g.sim,a)
  if role==3: hall.city.draw(hall,g.sim,a)
  else: hall.Field.belt(hall,g.sim,a)
  file=FileAccess.open("res://.tmp/mix/r%d.json"%role,FileAccess.WRITE)
  file.store_string(JSON.stringify(hall.commands))
  file.close()
 g.address.free()
 g.sound.score.free()
 g.comms.voice.free()
 g.sound.free()
 g.comms.free()
 g.votes.free()
 g.free()
 hall.free()
 quit()
