from pathlib import Path
def patch(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs: s=s.replace(a,b)
 p.write_text(s)
patch('test_shooter', ('Vector2(0,-28)','Vector2(0,-m.Vale.LIMIT.y)'),('a.p.y==-28','a.p.y==-m.Vale.LIMIT.y'))
patch('test_map',('check(king.goal.is_equal_approx(target),"King move")','check(g.sim.Fort.inside(0,king.goal),"King movement stays in courtyard")'))
patch('test_bots',('Vector2(51,28)','m.Vale.LIMIT'))
patch('test_vale',('[2,2,2,2]','[4,4,4,4]'),('Both flanks have one rich deposit of each type','Each half holds two rich deposits of each type'),('for step in 400:', 'for step in 700:'))
patch('test_motion',('box.end.x < -53. or box.position.x > 53.','box.end.x < -106. or box.position.x > 106.'))
patch('test_king',('Vector2(-35,-5)','Vector2(-68,-5)'),('Vector2(-35,0)','Vector2(-68,0)'),(' m.hurt(m.u[0],m.u[48],2000)\n m.hurt(m.u[0],m.u[4],500)\n check(m.u[4].respawn==16,"Longer respawn after palace falls")',' m.hurt(m.u[0],m.u[4],500)\n check(m.u[4].respawn==8,"Combat heroes respawn while the keep stands")'))
patch('test_balance',('for step in 120:', 'for step in 275:'),(' for unit in m.u.values():\n  if unit.k=="palace": unit.hp=0\n m.tick(.05)\n check(m.u[7].p.x<m.u[7].home.x and m.u[3].p==m.u[3].home,"Only the bot King advances after both palaces fall late")',' m.command(3,10,Vector2.ZERO)\n m.tick(.05)\n check(m.Fort.inside(0,m.u[3].p) and m.u[7].p==m.u[7].home,"Both Kings remain in their castles")'))
patch('test',(' var victim=m.u[4]', ' m.u[1].p=Vector2(-30,0)\n m.u[2].p=Vector2(-30,3)\n var victim=m.u[4]'),('Vector2(-42,-7)','Vector2(-82,-18)'),('Vector2(-47,7)','Vector2(-86,14)'),('Vector2(-47,-7)','Vector2(-86,-14)'),(' m.command(2,2,Vector2(-39,16))',' m.u[2].p=Vector2(-36,4)\n m.command(2,2,Vector2(-39,16))'),('m.u[0].p.x>-30','m.u[0].p.x>-64'),(' m.u[1].aim=Vector3.RIGHT',' m.u[1].p=Vector2(-34,0)\n m.u[1].aim=Vector3.RIGHT'),('for j in 9000:', 'for j in 54000:'))
p=Path('test.gd')
s=p.read_text()
s=s[:s.index(' check(m.winner==-1,"King defeat')]+''' check(m.winner==-1 and m.u[7].hp==m.u[7].cap,"An early attack cannot kill the King")
 var f=m.crowns[1].fort
 var palace=m.u[f.keep]
 m.hurt(m.u[0],palace,9999)
 check(palace.hp==palace.cap,"Heroes cannot destroy the keep")
 m.crowns[0].fort.ready=true
 var engine=m.spawn("siege",0,Vector2(70,0))
 m.hurt(engine,palace,9999)
 check(m.winner==0 and m.u[7].hp>0,"Siege victory with a living King")
'''+s[s.index(' if "full"'):]
p.write_text(s)
