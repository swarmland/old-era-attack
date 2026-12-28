from pathlib import Path
s=Path('.tmp/island-film/reel.gd').read_text()
s=s[:s.index('func reveal():')]+'''func view():
 var w=g.world
 var cam=w.cam
 var origin=w.pos(m.Dragon.DEN)
 g.hud.visible=false
 card.visible=false
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 w.showcase(-1,0,0.,1)
 m.effects.clear()
 var boss=m.u[m.raid.id]
 for j in 360:
  var t=j*DT
  var u=smoothstep(0.,6.3,t)
  m.clock=m.Dragon.WAKE+t
  m.raid.fight=t>=2.6
  boss.wait=clampf(5.12-t,0.,2.) if t>=3.12 else 0.
  if j<180:
   var angle=1.21-u*.86
   var radius=lerpf(5.34,8.25,u)
   cam.fov=42.
   var focus=origin+Vector3(0,4.02-.53*u,2.9-1.1*u)
   cam.position=focus+Vector3(sin(angle)*radius,1.18-2.11*u,cos(angle)*radius)
   cam.look_at(focus)
  else:
   var v=(t-6.)/6.
   cam.fov=46.
   var focus=origin+Vector3(0,3.31,.04)
   var angle=-1.33+.98*v
   cam.position=focus+Vector3(sin(angle)*15.8,-.69+2.14*v,cos(angle)*15.8)
   cam.look_at(focus)
   boss.wait=clampf(10.5-t,0.,2.) if t>=8.5 else 0.
   if j in [284,290,296,302]:
    var dest=m.Dragon.DEN+Vector2(0,2.5+3.7*((j-284)/6))
    m.fx(m.Dragon.DEN,dest,m.Dragon.FIRE)
    m.fx(dest,dest,m.Dragon.FIRE,2.24)
  g.play_effects()
  w.render(m,1,DT)
  w.view_model.visible=false
  await RenderingServer.frame_post_draw
 card.visible=true
 g.hud.visible=true

'''+s[s.index('func run():'):]
s=s[:s.index(' await voyage(false)')]+''' shot=3
 setup()
 await view()
 if "short" not in OS.get_cmdline_user_args():
  setup()
  for f in 360:
   frame=f
   play(f)
   card.visible=false
   await RenderingServer.frame_post_draw
 quit()
'''
Path('.tmp/wyrm2/film.gd').write_text(s)
