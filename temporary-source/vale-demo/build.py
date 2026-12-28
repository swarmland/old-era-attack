from pathlib import Path
s=Path('.tmp/four/shoot.gd').read_text().replace('var durations=[300,300,330,330]','var durations=[300,270,300,300]').replace('g.hud.compact=shot!=0','g.hud.compact=false').replace('g.choose_lineage([0,1,2,0]', 'g.choose_lineage([0,0,2,0]')
s=s.replace('   place(m.u[4],Vector2(5,0))','''   place(m.u[4],Vector2(2,0))
   m.humans[4]=true
   m.u[4].wait=1.65''').replace('   if f==39: g.issue(1,target)','''   if f==37: g.issue(1,target)''').replace('if f==68: g.issue(2,a.p)','if f==44: g.issue(2,target)').replace('if f in [93,225]', 'if f in [91,222]').replace('   if f==277: g.issue(1,target)','''   if f==178: g.issue(1,Vector2(-6.,-4.))
   if f==196: g.issue(10,target)''').replace('  if f==74: g.issue(0,boss.p)','''  if f==73: g.issue(g.Cmd.EQUIP+1,boss.p)
   if f==151: g.issue(g.Cmd.EQUIP,boss.p)
   if f==216: g.issue(g.Cmd.RELOAD,boss.p)
   if f==175: g.issue(g.Cmd.JUMP,boss.p)''').replace('  m.tick(.05)','''  m.tick(.05)
  if shot==1 and a.counter_until>m.clock and f%6==0: print("BLOCK ",f)''').replace(' print("ROLE ",shot," at ",Engine.get_frames_drawn())',''' print("ROLE ",shot," at ",Engine.get_frames_drawn())''')
s=s.replace('func run():','''func reveal():
 var w=g.world
 var cam=w.cam
 var at=w.pos(m.Dragon.DEN)
 g.hud.visible=false
 card.visible=false
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 w.showcase(-1,0,0.,1)
 m.effects.clear()
 var boss=m.u[m.raid.id]
 for j in 180:
  var u=j/180.
  var t=smoothstep(.1,1.,u)
  m.clock=m.Dragon.WAKE+j*DT
  m.raid.fight=true
  boss.wait=maxf(0.,3.82-j*DT)
  var angle=.84-u*1.06
  var radius=lerpf(5.8,14.8,t)
  cam.fov=43.+4.*t
  var focus=at+Vector3(0,4.26-1.24*t,2.41-2.41*t)
  cam.position=focus+Vector3(sin(angle)*radius,.52-1.84*t,cos(angle)*radius)
  cam.look_at(focus)
  w.render(m,1,DT)
  w.view_model.visible=false
  if not preview or j%15==0: await RenderingServer.frame_post_draw
 card.visible=true
 g.hud.visible=true

func run():''').replace('  setup()\n  for f','''  setup()
  if shot==3:
   await reveal()
   setup()
  for f''')
Path('.tmp/vale-demo/reel.gd').write_text(s)
