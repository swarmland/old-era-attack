from pathlib import Path
s=Path('.tmp/vale-demo/reel.gd').read_text()
s=s.replace('Vector2(-81,0)','Vector2(-288,156)').replace('g.focus=Vector2(-82.', 'g.focus=Vector2(-289.').replace(',-1.6*sin(t*.42)',',156.-1.6*sin(t*.42)').replace('g.zoom=26.+5.', 'g.zoom=32.+4.').replace('     if g.hud.Production','     pt+=Vector2(-207.,156.)\n     if g.hud.Production').replace('Vector2(-53.,0)','Vector2(-260.,156.)').replace('Vector2(-63.,0)','Vector2(-270.,156.)')
s=s.replace('func run():','''func voyage(fleet):
 g.reset()
 g.pick=2
 g.start("solo",false)
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 var w=g.world
 var cam=w.cam
 m=g.sim
 a=m.u[2]
 g.hud.visible=false
 card.visible=false
 w.showcase(-1,0,0.,2)
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 var boats=[]
 if fleet:
  place(a,Vector2(-238,151))
  for i in 2:
   var ship=m.spawn(["transport","warship"][i],0,Vector2(-239.+4*i,139.-6*i))
   ship.face=.23
   boats.append(ship)
 else:
  place(a,Vector2(-248.,157.))
  a.face=PI*.5
 for j in 150:
  var t=j/150.
  m.clock=j*DT
  if fleet:
   for i in 2:
    var b=boats[i]
    b.p=Vector2(-239.+4*i,139.-6*i)+Vector2(2.8,12.)*t
   var at=w.pos(boats[0].p,1.42)+Vector3(1.2,0,-2.)
   cam.position=at+Vector3(-4.+5.7*t,5.5-3.2*t,11.6)
   cam.fov=46.
   cam.look_at(at)
  else:
   a.p=Vector2(-248.+t*21.,157.)
   a.goal=a.p+Vector2.RIGHT*4.
   var at=w.pos(a.p,1.3)
   cam.position=at+Vector3(-5.,1.3+4.4*t*t,1.38+1.22*t)
   cam.fov=56.
   cam.look_at(at+Vector3(1.4,0.,0.))
  w.render(m,2,DT)
  if not preview or j%15==0: await RenderingServer.frame_post_draw
 card.visible=true
 g.hud.visible=true
 g.reset()

func run():''').replace(' for i in 4:\n  shot=i',' await voyage(false)\n for i in 4:\n  if i==1: await voyage(true)\n  shot=i')
s=s.replace(' if shot: g.reset()',' if g.me>=0: g.reset()').replace(' g.reset()\n g.pick=2',' if g.me>=0: g.reset()\n g.pick=2')
Path('.tmp/island-film/reel.gd').write_text(s)
