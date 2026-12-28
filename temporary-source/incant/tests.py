exec(open('.tmp/incant/edit.py').read().split("s=read('wizard')")[0])
s=read('test_wizard').replace('func check_kit(race):','''func finish(m):
 var a=m.u[2]
 if not a.spell:
  check(false,"Expected a pending cast")
  return
 var slot=a.spell.slot
 var mana=a.mana
 var end=a.spell.ends
 m.clock=end-.001
 m.resolve_strikes()
 check(a.spell and a.mana==mana and a.cd[slot]==0,"No early release or cost for slot "+str(slot))
 m.clock=end
 m.resolve_strikes()
 check(not a.spell,"Cast finishes at the deadline")

func check_kit(race):''')
for marker in ['check(friend.hp==','var ally=m.u[m.serial-1]','var ok=m.serial-start','check(a.mana==80 and a.cd[1]', 'check(ally.shield==1.', 'check(a.mana==40 and a.cd[3]', 'check(m.u[0].blind==0','check(enemy.get("slow_until",0)>m.clock', 'check(wall.hp==0','check(is_equal_approx(enemy.hp,enemy.cap-45','check(not plan[1].free']:
 s=s.replace(' '+marker,' finish(m)\n '+marker)
s=s.replace('check(a.mana==60 and m.strikes.size()==1','check(a.mana==80 and m.strikes.size()==1').replace(' m.clock=.66\n m.resolve_strikes()',' finish(m)\n check(a.mana==60 and m.strikes.is_empty(),label+"single impact cost")').replace('enemy.slow_until==2','enemy.slow_until==m.clock+2').replace('  m.command(2,action,a.p)','  m.command(2,action,a.p)\n  finish(m)').replace(' check(a.mana==80 and enemy.hp==enemy.cap,"Regular spell locks alternate")',' check(a.spell.action==1 and enemy.hp==enemy.cap,"Regular spell locks alternate")\n finish(m)').replace(' m.clock=.7\n m.resolve_strikes()',' finish(m)').replace(' m.clock=1\n m.resolve_strikes()',' finish(m)')
s=s.replace('func _initialize():','''func check_channel():
 var m=arena(0)
 var a=m.u[2]
 var b=m.u[4]
 b.p=Vector2.RIGHT*3
 a.fire=true
 a.aim=Vector3.RIGHT
 a.move=Vector2.RIGHT
 m.command(2,1,b.p)
 for i in 5: m.tick(.05)
 check(a.p==Vector2.ZERO and b.hp==b.cap and a.spell,"Casting holds position and suspends basic attacks")
 m.command(2,Cmd.CANCEL_CAST,a.p)
 check(not a.spell and m.strikes.is_empty() and a.mana==100 and a.cd[1]==0,"Cancel clears the pending strike without cost")
 m.command(2,1,b.p)
 m.burst(b,a.p,4,0,false,true)
 check(not a.spell and m.strikes.is_empty(),"Blind interrupts a spell")
 a.blind=0.
 m.command(2,1,b.p)
 m.hurt(b,a,a.cap*2.)
 check(not a.spell and m.strikes.is_empty(),"Death removes the telegraph and impact")
 m=arena(0)
 a=m.u[2]
 var tree=m.spawn("tree",2,Vector2.RIGHT*7)
 var spare=m.spawn("tree",2,Vector2.RIGHT*9)
 m.command(2,2,tree.p)
 check(tree.hp>0 and not m.has(0,"treant"),"Tree survives until release")
 tree.hp=0
 finish(m)
 check(spare.hp>0 and a.mana==100 and not m.has(0,"treant"),"Lost target cannot consume another tree")
 m.command(2,3,Vector2.RIGHT*12)
 check(not m.has(0,"wall"),"Wall is not solid during casting")
 m.Bots.handoff(m,2,false)
 check(not a.spell,"Control transfer clears the pending cast")

func _initialize():
 check_channel()''')
save('test_wizard',s)
s=read('test')
for cmd in ('m.command(2,0,m.u[0].p)','m.command(2,2,Vector2(-39,16))','m.command(2,3,Vector2(-25,0))','m.command(2,0,m.u[2].p)'):
 s=s.replace(cmd,cmd+'\n m.clock=m.u[2].spell.ends\n m.resolve_strikes()')
save('test',s)
s=read('test_map').replace(' g._unhandled_input(heal)\n check(', ' g._unhandled_input(heal)\n g.sim.clock=mage.spell.ends\n g.sim.resolve_strikes()\n check(').replace(' g.issue(3,Vector2(24,0))',' g.issue(3,Vector2(24,0))\n g.sim.clock=g.sim.u[g.me].spell.ends\n g.sim.resolve_strikes()')
save('test_map',s)
s=read('test_tutorial')
for line in (' practice_action.call()\n await refresh()', '  3: key(KEY_E)\n await refresh()', ' await refresh()\n check(g.tutorial.step==g.Tutorial.BACKUP,"Special role action")'):
 s=s.replace(line,line.replace(' await refresh()', ' if role==2:\n  for j in 12: g._process(.1)\n await refresh()'))
save('test_tutorial',s)
