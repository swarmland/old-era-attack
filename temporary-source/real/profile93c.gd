extends SceneTree
var g
func _initialize(): play.call_deferred()
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 print("READY")
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 var shots=[
  ["first",1,Vector2(33.,-2.),.086,-PI*.5,33.],
  ["hero",0,Vector2(33.,-2.),-.1,0.,33.],
  ["army",3,Vector2(33.,-2.),-.1,0.,26.]]
 for scene in shots:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p+Vector2(-7.,-.45) if key=="first" else p
  m.u[g.me].goal=m.u[g.me].p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false
  for i in 16:
   var side=i%2
   var point=p+Vector2((1. if side else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   m.spawn("cavalry" if i<8 else "soldier",side,point)
  m.crowns[0].summit={p=p+Vector2(1.,-4.),ends=30.}
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  var raised=m.crowns[0].summit
  var times=[[],[]]
  var start_state=hash([m.u,m.strikes,m.clock])
  for block in 12:
   var state=int(block%4 in [0,3])
   if state: m.crowns[0].summit=raised
   else: m.crowns[0].erase("summit")
   for i in 54:
    var start=Time.get_ticks_usec()
    g.camera(.016)
    g.world.render(m,g.me,.016)
    if i>=4: times[state].append(Time.get_ticks_usec()-start)
  assert(start_state==hash([m.u,m.strikes,m.clock]))
  for state in 2:
   var runs=times[state]
   runs.sort()
   print("PROFILE ",key," raised ",state," n ",runs.size()," median ",runs[150]," p95 ",runs[284]," us")
  print("BATCH ",g.world.formation.hoof_count," hooves ",g.world.formation.boot_count," boots")
 g.queue_free()
 await process_frame
 quit()
