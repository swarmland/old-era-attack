extends SceneTree
var g
func _initialize(): run.call_deferred()
func run():
 seed(22)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for shot in 2:
  if shot: g.reset()
  g.pick=[3,3,2,1,0,2][shot]
  g.wizard_race=2 if shot==5 else 0
  if shot: g.start("solo",false)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  var m=g.sim
  var a=m.u[g.pick]
  var skip=[0,0,0,144,196,198][shot]
  for j in skip:
   m.tick(.05)
   m.effects.clear()
  if shot==2: a.p=Vector2(-38.,.3)
  if shot==3: a.p=Vector2(-19.,0.)
  if shot==4: a.p=Vector2(-6.,-14.)
  if shot==5: a.p=Vector2(-13.,.4)
  g.focus=a.p
  for f in [96,144,150,165,120,210][shot]:
   var t=f/30.
   var move=Vector2.ZERO
   var fire=false
   match shot:
    1:
     g.focus=Vector2(-85.+t*4.6,0)
     g.zoom=26.+t*2.
     if f==52: g.issue(26,Vector2(-66.,-5.))
     if f in [75,97]: g.issue(21,Vector2.ZERO)
     if f==112: g.issue(1,Vector2(-58.,0))
    2:
     move=Vector2.RIGHT
     g.pitch=-.19-.11*t/5
     g.yaw=-PI/2+.09*sin(t*1.25)
     if f==94: g.issue(0,a.p)
    3:
     var b=m.u[5]
     var v=b.p-a.p
     g.yaw=lerp_angle(g.yaw,atan2(-v.x,-v.y),.18)
     g.pitch=lerpf(g.pitch,atan2(.26,v.length()),.2)
     if f<46: move=Vector2.RIGHT
     if f in [32,117]: g.issue(2,b.p)
     fire=f>40
     if f==126: g.issue(0,b.p)
    4:
     var b=m.u[4]
     if f==0: g.issue(10,Vector2(1,-14))
     if f==30: g.issue(1,b.p)
     if f==50: g.issue(10,b.p)
     if f==65: g.issue(0,b.p)
     if f==20: g.issue(2,a.p)
     if f==78: g.issue(3,b.p)
    5:
     g.pitch=-.29-.065*sin(t*.7)
     g.yaw=-PI/2-.06*sin(t)
     if f<71: move=Vector2.RIGHT
     if f==25: g.issue(2,Vector2(-0.5,-1.7))
     if f==88: g.issue(1,Vector2(4,0))
     if f==139: g.issue(3,Vector2(4,0))
     if f==174: g.issue(0,a.p)
     fire=f>61 and f<138
   if shot and f%3!=0:
    g.apply_controls(g.me,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
    m.tick(.05)
   g.acc=-1.
   g._process(1./30)
   if shot and f%15==0: print(m.notices)
   if f%45==0: print(shot," ",f," ",a.p," ",a.hp," ",a.cd)
   await RenderingServer.frame_post_draw
 quit()
