extends SceneTree
var g
var folder
func _initialize(): run.call_deferred()
func snap(key):
 g.hud.queue_redraw()
 for j in 3: await process_frame
 await RenderingServer.frame_post_draw
 var img=root.get_texture().get_image()
 img.save_png(folder+key+".png")
 img.resize(704,440)
 img.save_png(folder+key+"-s.png")
 print(key)
func run():
 folder="res://.tmp/polish/"+OS.get_cmdline_user_args()[0]+"/"
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await snap("menu")
 g.hud.customizing=true
 await snap("custom")
 g.hud.customizing=false
 for i in [0,3,1,2]:
  if g.me>=0: g.reset()
  g.pick=i
  g.start("solo",false)
  g.hud.compact=true
  await snap(str(i))
  if i==0:
   g.lobby.staging=true
   await snap("lobby")
   g.lobby.staging=false
  if i==3:
   g.hud.tools.page=2
   await snap("train")
   g.hud.tools.page=0
   g.hud.city.opened=true
   await snap("city")
   g.hud.city.opened=false
   g.set_map(true)
   await snap("map")
   g.set_map(false)
  else:
   g.set_build(true)
   await snap("shop"+str(i))
   g.set_build(false)
  g.hud.compact=false
  await snap("full"+str(i))
  if i==2:
   g.set_options(true)
   await snap("mage-pause")
   g.set_options(false)
  if i==0:
   g.set_options(true)
   await snap("pause")
   g.set_options(false)
   g.roster=true
   await snap("board")
   g.roster=false
 g.sim.winner=0
 await snap("end")
 g.reset()
 g.pick=3
 g.start_tutorial()
 await snap("tutorial")
 quit()
