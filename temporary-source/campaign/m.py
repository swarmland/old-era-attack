from pathlib import Path
p=Path("match.gd")
s=p.read_text().replace('const Guardians=', 'const Fort=preload("res://stronghold.gd")\nconst Guardians=')
s=s.replace('if p.distance_to(Vector2(-41+82*t,0))>17: return "Build within 17 m of your palace"','''if p.distance_to(Fort.point(t,Fort.KEEP))>27: return "Build within 27 m of your keep"
 if absf(p.x)>70. and absf(p.x)<102. and absf(p.y)<12.: return "Leave the castle and gate clear"''')
s=s.replace('"palace":[1300','"palace":[6000').replace('Vector2(41,0),Vector2(-41,0)','Fort.point(1,Fort.KEEP),Fort.point(0,Fort.KEEP)').replace('var relief = 120.','var development=1.').replace('(-34 if i!=3 else -46)','(-Fort.MUSTER if i!=3 else -81.)')
s=s.replace(' if a.has("summoner"): a=u[a.summoner]\n if not active(b) or a.t==b.t: return',''' if not active(b) or a.t==b.t: return
 if not Fort.permitted(self,a,b): return
 if b.k in ["king","palace"] or b.has("gate") or b.has("royal"): Fort.alarm(self,b.t)
 if a.has("summoner"): a=u[a.summoner]''')
s=s.replace(' credit(a,b)',''' if b.has("gate"): announce("Gate down   ·   Enter the courtyard",a.t)
 if b.k in ["palace","king"] and winner<0: winner=1-b.t
 credit(a,b)''')
s=s.replace('return p.clamp(Vector2(-51,-28),Vector2(51,28))','return p.clamp(-Vale.LIMIT,Vale.LIMIT)').replace(' a.p=clamp_map(q)',' a.p=Fort.constrain(self,a,clamp_map(q))')
s=s.replace('var city = Vector2(-41+82*t,0)','var city = Fort.point(t,Fort.MUSTER+5.)').replace(' if i in [1,2,5] and not',' if i==5 and not crowns[t].fort.ready: return note(a,"Develop your kingdom before training siege")\n if i in [1,2,5] and not')
s=s.replace('  if not has(a.t,"palace"): return note','  if not has(a.t,"palace"): return note').replace(' if i==11:', ' if i==Fort.REINFORCE and a.role==3: return Fort.reinforce(self,a.t)\n if i==11:')
s=s.replace('Vector2(-35+70*a.t,0)','Fort.point(a.t,Fort.MUSTER)').replace('Vector2(41-82*a.t,0)','Fort.point(1-a.t,Fort.KEEP)')
s=s.replace('-42*sign_x,-7*sign_x','-76*sign_x,-13*sign_x').replace('-47*sign_x,7*sign_x','-86*sign_x,14*sign_x').replace('-47*sign_x,-7*sign_x','-86*sign_x,-14*sign_x')
s=s.replace(' if not has(t,"armory"): return\n var wave=int(clock/8)',''' if not has(t,"armory"): return
 var f=crowns[t].fort
 if not f.reinforced and money[2]>=140 and money[0]>=120 and clock>360: Fort.reinforce(self,t)
 var wave=int(clock/8)''').replace('if workers<3 and','if workers<5 and').replace(' if workers==0: return',' if workers<4 or wave%2==1: return').replace(' if has(t,"academy") and money',' if f.ready and has(t,"academy") and money')
a=s.index(' if clock>=relief:')
b=s.index(' if clock>=next_wave:',a)
s=s[:a]+''' if clock>=development:
  development+=1.
  for t in 2: Fort.develop(self,t)
'''+s[b:]
s=s.replace('   if not humans.has(t*4+3): govern(t)','   if not humans.has(t*4+3): govern(t)\n   Fort.plan(self,t)')
a=s.index(' var last_stand=')
b=s.index(' # Vary initiative',a)
s=s[:a]+''' var depart=shrine.opens-14
 var due=clock>=depart and shrine.owner<0
 for team in 2: Bots.plan(self,team,due and not crowns[team].fort.ready,false)
'''+s[b:]
s=s.replace(' if winner>=0: return\n clock',' if winner>=0: return\n clock').replace(' for a in turns:\n  if a.life',' for a in turns:\n  if winner>=0: break\n  if a.life')
s=s.replace('  if last_stand and a.k=="king" and not player: dest=u[7-4*a.t].p','  var fort=crowns[a.t].fort')
a=s.index('  if not escort and not rallying and not guarding')
b=s.index('  var enemy = null',a)
s=s[:a]+'''  var raiding=false
  var clearing=false
  if a.has("royal"):
   dest=a.home
   guarding=true
  elif hero and not player and a.role!=3 and not escort and not rallying:
   if fort.alarm>clock and a.role==2:
    runner=false
    dest=Fort.point(a.t,Fort.FRONT-2.)
    if a.p.distance_to(a.home)>30 and a.return_cd<=0 and a.recall<=0: command(a.id,11,a.home)
   elif not runner and fort.focus>=0 and u.has(fort.focus):
    dest=u[fort.focus].p
    clearing=true
   elif not runner and fort.ready:
    raiding=true
    dest=Fort.point(1-a.t,81.)
   elif not runner: dest=Vector2(24*(1-2*a.t),0)
  elif not hero and not directed and not guarding and not fort.ready:
   dest=Vector2(18*(1-2*a.t),0)
''' +s[b:]
s=s.replace('   if b.hp<=0: continue\n   var d = a.p.distance_to(b.p)-b.r','''   if b.hp<=0: continue
   if not Fort.permitted(self,a,b): continue
   var d = a.p.distance_to(b.p)-b.r
   if clearing and b.p.distance_to(dest)>10 and d>4: continue
   if a.has("royal") and not Fort.inside(a.t,b.p): continue''')
s=s.replace('if b.t==2 and not player and d>4:', 'if b.t==2 and not player and not clearing and d>4:')
s=s.replace('  if a.job==-2 and has(1-a.t,"palace"):\n   enemy=palaces[1-a.t]','''  if a.k=="siege" and fort.ready and not directed and not guarding:
   enemy=palaces[1-a.t]
  if raiding and not Fort.inside(1-a.t,a.p):
   var gate=crowns[1-a.t].fort.gate
   if Fort.living(self,gate) and a.p.distance_to(u[gate].p)<16: enemy=u[gate]
   elif absf(a.p.x)>60: dest=Fort.point(1-a.t,Fort.FRONT+2. if absf(a.p.y)<2. else Fort.FRONT-3.)''')
s=s.replace('and (a.job!=-2 or not blocked(a,enemy)):',':').replace('gap>s[2] or (a.job==-2 and blocked(a,enemy))','gap>s[2]')
s=s.replace(' for t in 2:\n  if not has(t,"palace") and u[3+t*4].hp<=0: winner=1-t\n reset_index()',' reset_index()')
p.write_text(s)
