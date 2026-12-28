extends SceneTree
var g
func _initialize(): run.call_deferred()
func shot(tag):
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 var pic=root.get_texture().get_image()
 pic.save_jpg("res://.tmp/style/"+tag+".jpg",.96)
 print("SHOT ",tag)
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await shot("menu")
 for i in [0,2,1,3]:
  g.reset()
  g.pick=i
  if i==2: g.choose_lineage(1)
  g.start("solo",false)
  if i==3:
   g.hud.tools.page=g.hud.tools.TRAIN
   await shot("train")
   g.hud.tools.page=g.hud.tools.BUILD
   await shot("build")
   g.set_options(true)
   await shot("pause")
   continue
  if i==2:
   var a=g.sim.u[g.me]
   a.gold=370
   a.points=2
   a.level=9
   a.ranks[0]=2
   a.items=["Vitality","Quicksilver","Fang"]
   a.forged=1
  g.set_build(true)
  await shot(["warrior","shooter","wizard"][i])
  g.set_build(false)
  if i!=1: await shot("hud"+str(i))
 quit()
