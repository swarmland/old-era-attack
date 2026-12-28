s=open('.tmp/premechanics/match.gd').read()
s=s.replace('func spawn(k,t,p):',open('.tmp/rules').read()+'func spawn(k,t,p):')
s=s.replace('alt=false','alt=false,recall=0.,return_cd=0.')
s=s.replace(' b.hit=.13',''' b.hit=.13
 if b.id<8:
  interrupt(b)
  if a.id<8:
   if not contributors.has(b.id): contributors[b.id]={}
   contributors[b.id][a.id]=clock+6.''')
s=s.replace('  b.move=Vector2.ZERO','  b.move=Vector2.ZERO\n  b.target=-1\n  b.scope=false\n  b.boost=0.\n  b.blind=0.')
s=s[:s.index(' if a.t<2:\n  banks[a.t]')]+''' credit(a,b)

'''+s[s.index('func burst('):]
s=s.replace('  if heal and b.t==a.t: b.hp=minf(b.cap,b.hp+d)','''  if heal and b.t==a.t:
   if b.hp<b.cap: helped(a,b)
   b.hp=minf(b.cap,b.hp+d)''')
s=s.replace(' if i==10:', ''' if i==11:
  if a.recall>0: return interrupt(a)
  if not has(a.t,"palace"): return note(a,"Palace destroyed")
  if a.return_cd>0 or a.blind>0: return
  a.goal=a.p
  a.target=-1
  a.scope=false
  a.recall=RECALL_SECONDS
  return
 if i==10:
  interrupt(a)''')
s=s.replace(' var rad = a.items.count',' interrupt(a)\n var rad = a.items.count')
s=s.replace('       b.boost=4','       helped(a,b)\n       b.boost=4')
s=s.replace('if b.t==a.t and b.p.distance_to(p)<10: b.shield=6','''if b.hp>0 and b.t==a.t and b.p.distance_to(p)<10:
       helped(a,b)
       b.shield=6''')
s=s.replace('    3: burst(a,q if a.alt else a.p,(4 if a.alt else 8)+rad,132)','    3: windup(a,q if a.alt else a.p,(4 if a.alt else 8)+rad,150,.8)')
s=s.replace('    0: burst(a,q,5+rad,105)','    0: windup(a,q,5+rad,120,.95)')
s=s.replace('    1: burst(a,q,(2.5 if a.alt else 5)+rad,115 if a.alt else 78)','    1: windup(a,q,(2.5 if a.alt else 5)+rad,132 if a.alt else 95,.65)')
s=s.replace('    3:\n     for j in ([-2','''    3:
     var count=0
     var across=a.p.direction_to(q).orthogonal()
     if across==Vector2.ZERO: return note(a,"Aim away from yourself")
     for j in ([-2''').replace('q+a.p.direction_to(q).orthogonal()*3.3*j','q+across*3.3*j')
s=s.replace('       if solid(b) and at.distance_to(b.p)<b.r+1.3: free=false','       if b.hp>0 and at.distance_to(b.p)<b.r+1.3: free=false').replace('      if free: spawn("wall",a.t,at).life=7 if a.alt else 10','''      if free:
       spawn("wall",a.t,at).life=7 if a.alt else 10
       count+=1
     if count==0: return note(a,"No open ground for a wall")''')
s=s.replace(' clock+=dt',''' clock+=dt
 resolve_strikes()
 update_shrine(dt)
 while not feed.is_empty() and feed.back()[2]<clock: feed.pop_back()''')
s=s.replace('   for j in 4: a.cd','   a.return_cd=maxf(0,a.return_cd-dt)\n   for j in 4: a.cd')
s=s.replace('  if a.blind>0: continue','   if channel(a,dt): continue\n  if a.blind>0: continue')
s=s.replace('  if a.k=="king" or player: dest=a.goal','''  if a.k=="king" or player: dest=a.goal
  var runner=hero and not player and a.role==(0 if shrine.round%2==0 else 2) and clock>=shrine.opens-7 and shrine.owner<0 and has(1-a.t,"palace") and has(a.t,"palace")
  if runner: dest=shrine.p
  if hero and not player and a.role==2 and a.cd[0]<=0 and a.mana>=20:
   var injured=null
   var lowest=.7
   for id in range(a.t*4,a.t*4+4):
    var friend=u[id]
    if friend.hp>0 and friend.hp/friend.cap<lowest and friend.p.distance_to(a.p)<=18:
     lowest=friend.hp/friend.cap
     injured=friend
   if injured: command(a.id,0,injured.p)''')
s=s.replace('   if b.t==2 and not player and d>4: continue','''   if runner and b.p.distance_to(shrine.p)>SHRINE_RADIUS+1.: continue
   if b.t==2 and not player and d>4: continue''')
s=s.replace('   if hero and not player:\n    if a.role==0','''   if hero and not player:
    if a.role==0''')
s=s.replace('   if not player or (a.role==0 and a.target==enemy.id):','   if (not player and (not runner or gap>s[2] or a.p.distance_to(shrine.p)<SHRINE_RADIUS)) or (a.role==0 and a.target==enemy.id):')
s=s.replace('  if speed>0 and (not player','''  if hero and not player and a.role!=3:
   for strike in strikes:
    if u[strike.source].t==a.t or strike.ends-clock>strike.duration*.7: continue
    var away=strike.p.direction_to(a.p)
    if away==Vector2.ZERO: away=Vector2.RIGHT if a.t==0 else Vector2.LEFT
    if a.p.distance_to(strike.p)<strike.r+a.r+.2:
     dest=strike.p+away*(strike.r+a.r+.4)
     break
  if speed>0 and (not player''')
open('match.gd','w').write(s)
