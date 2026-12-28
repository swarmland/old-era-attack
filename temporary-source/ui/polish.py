p='hud.gd'
s=open(p).read()
i=s.index('  for i in 4:\n   var p=Vector2(44+')
j=s.index('  for j in 10:',i)
s=s[:i]+'''  for i in 4:
   var p=Vector2(28+i%2*120,125+36*floori(i/2.))
   var tint=atlas.RESOURCE_COLORS[i]
   gradient(Rect2(p,Vector2(116,33)),Color(tint,.12),Color(tint,.02),true)
   atlas.resource(p+Vector2(13,16),i,1.25)
   var amount=str(bank[i])
   var digits=16 if amount.length()<5 else 14
   label(p.x+28,p.y+22,amount,digits,IVORY,bold)
   label(p.x+94,p.y+21,sim.Vale.RESOURCES[i],13,FAINT,body,true)
   for j in mini(working[i],10): box(p.x+4+j*11,p.y+30,8,2,tint)
'''+s[j:]
s=s.replace('  if a.hp<=0 and atlas.expanded','  if a.hp<=0 and atlas.expanded')
i=s.index(' if a.hp<=0 and atlas.expanded and sim.winner<0:')
j=s.index(' if game.tutorial and not game.options',i)
s=s[:i]+''' if a.hp<=0 and not atlas.expanded:
  box(0,0,size.x,size.y,Color("08162880"))
  var x=mid-249
  var y=cy-79
  var tint_respawn=TEAMS[a.t]
  frame(x,y,498,158)
  gradient(Rect2(x+2,y+2,494,109),Color(tint_respawn,.14),Color(tint_respawn,0.),true)
  draw_circle(Vector2(x+62,y+58),38,BASE)
  draw_arc(Vector2(x+62,y+58),37,0,TAU,64,LINE,3,true)
  draw_arc(Vector2(x+62,y+58),37,-PI/2,-PI/2+TAU*clampf(a.respawn/maxf(1.,a.get("respawn_time",a.respawn)),0.,1.),64,tint_respawn,4,true)
  label(x+62,y+69,"%ds"%ceili(a.respawn),29,IVORY,bold,true)
  label(x+123,y+48,"Returning to the castle",26,IVORY,title)
  var briefing="%d springs held    ·    %d active sites"%[sim.crowns[a.t].town.claims,f.held]
  if f.alarm>sim.clock: briefing="Castle under attack    ·    Defend the King"
  elif f.ready: briefing=goal_text
  elif sim.shrine_open(): briefing="Shrine open    ·    %ds remaining"%ceili(sim.shrine.closes-sim.clock)
  elif sim.Dragon.awake(sim): briefing="Veyra is awake at the northern mines"
  label(x+123,y+80,briefing,16,GOLD,bold)
  box(x+15,y+109,468,1,LINE)
  for i in 3:
   var bx=x+24+i*158
   keycap(bx,y+122,["M","L","T"][i])
   label(bx+33,y+139,["Battlefield","Water map","Roster"][i],15,FAINT,bold)
'''+s[j:]
open(p,'w').write(s)
p='match.gd'
s=open(p).read().replace('  b.respawn=8.+2.*mini(5,floori(clock/300.))','  b.respawn=8.+2.*mini(5,floori(clock/300.))\n  b.respawn_time=b.respawn')
open(p,'w').write(s)
p='tactical_map.gd'
s=open(p).read().replace('func spring_at(cursor):','''func spring_label(p):
 return Rect2(p.x+(49 if p.x>bounds.get_center().x else -188),p.y-16,139,32)

func spring_at(cursor):''').replace('  if spring_row(i).has_point(cursor) or project(sites[i].p).distance_to(cursor)<=20: return sites[i]','''  var p=project(sites[i].p)
  if spring_row(i).has_point(cursor) or p.distance_to(cursor)<=20 or spring_label(p).has_point(cursor): return sites[i]''').replace('  var left=tip.x if direction>0 else tip.x-139\n  hud.box(left,p.y-16,139,32,INK)','  var left=spring_label(p).position.x\n  hud.box(left,p.y-16,139,32,INK)')
s=s.replace('  var summary=hover_text if hover_text!="" else details','''  var summary=hover_text if hover_text!="" else details
  if a.hp<=0: summary="Return in %ds    ·    "%ceili(a.respawn)+summary''')
s=s.replace('  if i==1 and not expanded and not b.rich and not assigned.has(b.id):','  if i==1 and not expanded and not b.rich and not assigned.has(b.id):\n   if a.role!=3: continue')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace('    if spring and not atlas.bounds.has_point(e.position):','    if spring and (not atlas.bounds.has_point(e.position) or atlas.spring_label(atlas.project(spring.p)).has_point(e.position)):')
open(p,'w').write(s)
