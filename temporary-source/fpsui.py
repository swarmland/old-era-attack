s=open('.tmp/preshooter/hud.gd').read()
s=s.replace('  if i>=11: game.race=i-11','  if i>=11 and game.pick==1: game.shooter_race=i-11\n  elif i>=11: game.race=i-11')
s=s.replace('func race_picker():','''func race_picker():
 var shooter=game.pick==1
 var race=game.shooter_race if shooter else game.race''')
s=s.replace(' var chosen=i==game.race',' var chosen=i==race')
s=s.replace(' label(x+462,y+34,"The first King locks the race for the team.",16,FAINT)',' label(x+462,y+34,"Your Shooter chooses independently." if shooter else "The first King locks the race for the team.",16,FAINT)')
s=s.replace('label(bx+76,y+115,["Gold','label(bx+76,y+115,S.TITLES[i] if shooter else ["Gold')
s=s.replace(' var race=game.race\n var lines',''' if shooter:
  label(x+25,y+170,S.TRAITS[race],17,K.COLORS[race],bold)
  label(x+179,y+170,S.PASSIVE_TEXT[race],17,IVORY)
  label(x+25,y+203,"R   "+S.POWERS[race],17,K.COLORS[race],bold)
  label(x+179,y+203,S.ACTIVE_TEXT[race],17,IVORY)
  label(x+25,y+242,"Land 3 direct hits on units to trigger your trait. Charge fades after 4s without a hit.",16,FAINT)
  return
 var lines''')
s=s.replace(' if game.pick==3:\n  race_picker()', ' if game.pick in [1,3]:\n  race_picker()')
s=s.replace('  frame(18,78,259,192)','  frame(18,78,259,192)')
s=s.replace('  for j in 4:\n   var x=33+j*57','''  if a.role==1:
   keycap(33,221,"4")
   label(70,238,"Prism   ·   2 hits",15,IVORY)
   label(205,238,"Owned" if "Prism" in a.items else "100g",14,GOLD if a.gold>=100 else FAINT,bold)
   label(33,261,"  ".join(a.items) if a.items else "4 open slots",13,FAINT)
   return
  for j in 4:
   var x=33+j*57''')
s=s.replace('func events(sim,a):',open('.tmp/fpsui').read()+'\nfunc events(sim,a):')
s=s.replace('  if b.id>=8 and b.hp==b.cap','''  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t:
   diamond(q.x-51,q.y-10,7,GOLD)
   diamond(q.x-51,q.y-10,4,INK)
  if b.id>=8 and b.hp==b.cap''')
s=s.replace(' frame(mid-332,16,664,65)',' if r==1: shooter_display(a,sim)\n frame(mid-332,16,664,65)')
s=s.replace('  var royal=r==3 and j==3','  var royal=r==3 and j==3\n  var racial=r==1 and j==3')
s=s.replace('  var accent=hue if ready else FAINT','  if racial: hue=K.COLORS[a.lineage]\n  var accent=hue if ready else FAINT')
s=s.replace('  box(x,bottom-57,144*(1.-a.cd[j]/sim.TIMES[r][j]),2,accent)','  var duration=S.COOLDOWNS[a.lineage] if racial else sim.TIMES[r][j]\n  box(x,bottom-57,144*(1.-a.cd[j]/duration),2,accent)')
s=s.replace('  if royal: crest(', '  if racial: crest(Vector2(x+29,bottom-91),a.lineage,.95)\n  elif royal: crest(')
s=s.replace('  if royal:\n   skill=', '  if racial: skill=S.POWERS[a.lineage]\n  if royal:\n   skill=')
s=s.replace('if r==2: bar(mid-474','if r==1 and a.barrier>0: bar(mid-474,bottom-68,207,5,a.barrier/30.,K.COLORS[a.lineage])\n if r==2: bar(mid-474')
open('hud.gd','w').write(s)
s=open('.tmp/preshooter/world.gd').read().replace('const REALMS=["king"', 'const REALMS=["shooter","king"')
s=s.replace('   variant+=2*race','   if b.k=="shooter": race=b.lineage\n   variant+=2*race')
s=s.replace('  view_model.position=', '  view_model.style(a,sim.clock)\n  view_model.position=')
s=s.replace('   var r = 38 if b.k=="shooter" else (25 if b.k=="scout" else 18)','   var r = sim.sight_radius(b)')
s=s.replace('  for strike in sim.strikes:', '''  for slot in [1,5]:
   var owner=sim.u[slot]
   if owner.haven_until>sim.clock and (owner.t==team or sim.seen(owner.haven,team)):
    var hue=Color("55edcb") if owner.t==team else Color("ff7755")
    field(index,owner.haven,sim.Shooter.RADIUS,hue,(owner.haven_until-sim.clock)/5.,true)
    index+=1
  for strike in sim.strikes:''')
open('world.gd','w').write(s)
s=open('.tmp/preshooter/tactical_map.gd').read().replace(' view(a)\n for b in sites:', ''' view(a)
 for id in [1,5]:
  var owner=sim.u[id]
  if owner.haven_until>sim.clock and (owner.t==a.t or sim.seen(owner.haven,a.t)):
   ring(project(owner.haven),scale*sim.Shooter.RADIUS,hud.TEAMS[owner.t],2.)
 for b in sites:''')
s=s.replace('  if b.id==a.id: continue\n  var p=project(b.p)','  if b.id==a.id: continue\n  var p=project(b.p)\n  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t: ring(p,10*s,GOLD,2.)')
open('tactical_map.gd','w').write(s)
