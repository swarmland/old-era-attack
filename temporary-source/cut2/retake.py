s=open('two.gd').read().replace('for s in [8,9,10,11,12,13,14,15,16]:','for s in [8,9,13,16,17,18,19,20]:\n  g.side=1 if s==19 else 0').replace('setup(3 if','setup(1 if s in [17,18,20] else (0 if s==19 else 3) if s>=17 else 3 if').replace('8:Vector2(-17,0),9:Vector2(-6,15)','8:Vector2(-2,0),9:Vector2(-144,53)').replace('16:Vector2(0,-46)','16:Vector2(0,-46),17:Vector2(-144,53),18:Vector2(-2,0),19:Vector2(-6,0),20:Vector2(-144,42)').replace('target.hp=282.','target.hp=545.').replace('var length={11:156','var length={19:126,11:156')
s=s.replace('  for f in length:', '''  if s in [17,18]:
   g.hud.visible=false
   put(a,p+Vector2(-4,0))
   for j in 7:
    var ar=unit("archer",0,p+Vector2(-1.4*(j%2),j*1.1-3.3))
    var enemy=unit("soldier",1,p+Vector2(8+j%2,j-3))
    m.RTS.assign(m,a,ar,m.RTS.ATTACK,enemy.p,enemy.id)
    m.RTS.assign(m,a,enemy,m.RTS.HOLD,enemy.p,-1)
    ar.wait=j*.105
  if s==19:
   put(a,p)
   put(m.u[1],p+Vector2(-5,0))
   for j in 10:
    var b=unit("soldier",0,p+Vector2.from_angle(j*TAU/10.)*4.9)
    b.target=4
   m.command(4,2,m.u[1].p)
  if s==20:
   for b in m.u.values():
    if b.k=="water" and b.p==p:
     target=m.Gear.chest_point(b)
     for id in b.guards: m.u[id].hp=0
   put(a,target+Vector2(0,7.))
   g.yaw=0
   a.reserve[0]=12
   a.ammo[0]=4
   g.set_build(true)
   Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
  for f in length:
   if s==19:
    if f==10: m.command(4,0,p)
    if f==63: m.command(4,3,p)
    g.apply_controls(1,Vector2.ZERO,Vector3(1,-.08,0).normalized(),true)
   if s==20:
    if f==13: m.command(1,m.Cmd.TUNE,p)
    if f==31: g.set_build(false)
    if f==59: m.command(1,m.Cmd.RELOAD,p)
    g.pitch=-.19-.24*smoothstep(46.,79.,f)
    g.apply_controls(1,Vector2.UP if f>=39 and f<63 else Vector2.ZERO,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,false)''')
s=s.replace('   RenderingServer.force_draw','''   if s in [17,18]:
    w.view_model.visible=false
    look(w.pos(p,1.15),Vector3(4.-2.*t,1.8,6.-1.5*t) if s==17 else Vector3(-5.+2.*t,2.6,4.),42.)
   if s==16:
    g.hud.visible=false
    look(w.pos(p+Vector2(0,3.5),1.7),Vector3(10.-12.*t,4.2,12.),48.)
   RenderingServer.force_draw''').replace('target.hp if target!=null else 0','target.hp if s==13 else 0')
open('four.gd','w').write(s)
