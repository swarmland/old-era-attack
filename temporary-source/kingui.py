s=open('.tmp/preking/hud.gd').read().replace('func menu():',open('.tmp/kingui').read()+'func menu():').replace('  if i in [9,10]:','  if i>=11: game.race=i-11\n  elif i in [9,10]:').replace(' var x = size.x-358',' if game.pick==3:\n  race_picker()\n  return\n var x = size.x-358')
s=s.replace(' if role==3 and Rect2(18,78',''' if role==3 and Rect2(18,593,259,153).has_point(p):
  for j in 4:
   if squad_box(j).has_point(p): game.army=j
  return true
 if role==3 and Rect2(18,78''')
s=s.replace('  label(34,112,"City orders",24,IVORY,title)','''  var race=sim.crowns[a.t].race
  command_panel(a,sim)
  crest(Vector2(47,104),race,.77)
  label(72,112,K.NAMES[race],22,K.COLORS[race],title)''')
s=s.replace('   label(68,y+17,"University" if j==8 else sim.ORDERS[j].capitalize(),16,IVORY if enough else FAINT)','''   var unit_color=K.COLORS[race] if sim.ORDERS[j]==K.SPECIALTY[race] else IVORY
   label(68,y+17,K.name_of(sim.ORDERS[j],race),16,unit_color if enough else FAINT)''')
s=s.replace('  label(33,565,"Click ground   ·   Esc cancels" if game.placement>=0 else "Aim at open ground to build",15,GOLD if game.placement>=0 else FAINT)','''  label(33,565,"Click ground   ·   Esc cancels" if game.placement>=0 else ["+50% gold from mines","+50% wood from forests","+50% stone from quarries"][race],15,K.COLORS[race])''')
s=s.replace('  if b.id>=8 and b.hp==b.cap and b.k!="guard": continue','''  if r==3 and b.t==a.t and b.job!=-2 and K.group(b.k)>0 and game.army in [0,K.group(b.k)]:
   var at=cam.unproject_position(game.world.pos(b.p,.12))
   draw_arc(at,clampf(410/game.zoom,7,18),0,TAU,28,Color("71ffedcc"),1.6,true)
  if b.id>=8 and b.hp==b.cap and b.k!="guard": continue''')
s=s.replace('  draw_arc(p,radius,0,TAU,48,GOLD,2.5,true)','''  var where=sim.clamp_map(game.world.point(p))
  var error=sim.placement_error(a.t,game.placement-20,where)
  var tint=TEAMS[0] if error=="" else TEAMS[1]
  draw_circle(p,radius,Color(tint,.25))
  draw_arc(p,radius,0,TAU,48,tint,2.5,true)
  if error!="" and p.x>280:
   var tx=clampf(p.x,140,size.x-140)
   box(tx-135,p.y+radius+4,270,31,INK)
   label(tx,p.y+radius+25,error,15,tint,bold,true)''')
s=s.replace('  label(x,43,("TIDE" if t==0 else "EMBER")+("   /   YOU" if t==a.t else ""),15,TEAMS[t],bold)','  label(x,43,("TIDE" if t==0 else "EMBER")+"  ·  "+K.NAMES[sim.crowns[t].race],14,TEAMS[t],bold)')
s=s.replace('  var ready=a.cd[j]<=0 and (a.role!=2 or a.mana>=20)','  var royal=r==3 and j==3\n  var ready=a.cd[j]<=0 and (a.role!=2 or a.mana>=20) and (not royal or sim.banks[a.t][3]>=15)')
s=s.replace('  sigil(Vector2(x+29,bottom-91),r*4+j,accent)','  if royal: crest(Vector2(x+29,bottom-91),sim.crowns[a.t].race,.95)\n  else: sigil(Vector2(x+29,bottom-91),r*4+j,accent)')
s=s.replace('  label(x+57,bottom-73,(sim.ALTERNATE if a.alt and r in [0,2] else sim.SKILLS)[r][j],15,IVORY if ready else FAINT)','''  var skill=(sim.ALTERNATE if a.alt and r in [0,2] else sim.SKILLS)[r][j]
  if royal:
   skill=K.POWERS[sim.crowns[a.t].race]
   if a.cd[j]<=0:
    atlas.resource(Vector2(x+121,bottom-103),3,.95)
    label(x+91,bottom-98,"15",14,FAINT if ready else TEAMS[1],bold)
  label(x+57,bottom-73,skill,15,IVORY if ready else FAINT)''').replace('  if not ready: label(x+94','  if not ready and (not royal or a.cd[j]>0): label(x+94')
s=s.replace('  var race=sim.crowns[a.t].race\n  command_panel','  var race=sim.crowns[a.t].race\n  command_panel')
s=s.replace(' label(x+783,y+34,"",14,FAINT)\n','')
open('hud.gd','w').write(s)
