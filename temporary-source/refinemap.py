p='tactical_map.gd'
s=open(p).read().replace('var game\n','var game\nvar textured_sites=[]\n')
s=s.replace('var textured_sites=[]\n','')
s=s.replace('   if border<2.5+n*1.6:', '''   if absf(p.y-2.7-n*.4)<.18 and p.x<38.: c=c.lightened(.16)
   if border<2.5+n*1.6:''')
s=s.replace('    if absf(town-6.8)<.16: c=Color("98845a")','''    if absf(town-6.8)<.16: c=Color("98845a")
    if town<6.6 and p.y<5.6 and absf(p.x-41.)<4.8: c=Color("544d40")
    if absf(p.x-41.)<.76 or p.y<.76: c=Color("907d57")''')
s=s.replace('   poly(p,[-7,6,0,-9,7,6],INK,s)\n   poly(p,[-5,5,0,-6,5,5],c,s)\n   poly(p,[0,-6,0,5,5,5],Color("47a06a"),s)','''   poly(p,[-7,6,-4,0,-6,0,0,-10,6,0,4,0,7,6],INK,s)
   poly(p,[-5,5,-2,-1,-4,-1,0,-7,4,-1,2,-1,5,5],c,s)
   poly(p,[0,-7,4,-1,2,-1,5,5,0,5],Color("399467"),s)''')
s=s.replace('  hud.label(p.x,p.y+5,["W","S","M"][role],14,c,hud.bold,true)','''  match role:
   0:
    line(p+Vector2(-5,5),p+Vector2(5,-5),c,2.7)
    line(p+Vector2(-5,-1),p+Vector2(1,5),c,2.)
   1:
    ring(p,4.5,c,1.4)
    for j in 4:
     var d=Vector2.from_angle(j*PI*.5)
     line(p+d*2.5,p+d*7,c,1.6)
   2:
    poly(p,[0,-8,2,-2,7,0,2,2,0,8,-2,2,-7,0,-2,-2],c)''')
s=s.replace(' var actors=[]',' var sites=[]\n var actors=[]')
s=s.replace('   var i=sim.SITES.find(b.k)\n   resource(p,i,s*(.74 if i==1 else 1.))\n   tag(p,["Gold mine","Forest","Stone","Water"][i])','   sites.append(b)')
s=s.replace(' view(a)\n for b in actors:', ''' view(a)
 for b in sites:
  var p=project(b.p)
  var i=sim.SITES.find(b.k)
  if expanded:
   disc(p,14 if i!=1 else 10,Color("041c2566"))
   if i!=1: ring(p,15,Color(RESOURCE_COLORS[i],.53))
  resource(p,i,s*(.85 if i==1 else 1.))
  tag(p,["Gold mine","Forest","Stone","Water"][i])
 for b in actors:''')
s=s.replace('  if b.hp>0:\n   castle(p,hud.TEAMS[b.t],s)','''  if expanded:
   var name_pos=p+Vector2(0,-scale*8.4)
   hud.box(name_pos.x-48,name_pos.y-12,96,24,Color("07151ccd"))
   hud.label(name_pos.x,name_pos.y+5,["T I D E","E M B E R"][b.t],14,hud.TEAMS[b.t],hud.bold,true)
  if b.hp>0:
   castle(p,hud.TEAMS[b.t],s if expanded else .88)''')
s=s.replace('  champion(p,hud.TEAMS[b.t],b.role,s)','  champion(p,hud.TEAMS[b.t],b.role,s if expanded else .77)')
s=s.replace('  ring(p,(10.+sin(game.elapsed*4)*1.5)*s,Color("fff7c9bc"),1.5)','  ring(p,(9.+sin(game.elapsed*4)*1.35)*s,Color("fff7c9ed"),1.5)')
s=s.replace(' hud.label(x,y+344,"RESOURCES",14,GOLD,hud.bold)',''' hud.box(x+8,y+322,10,10,hud.TEAMS[a.t])
 disc(Vector2(x+125,y+327),5,hud.TEAMS[a.t])
 hud.label(x+29,y+333,"Building",16,PAPER)
 hud.label(x+140,y+333,"Troop",16,PAPER)
 hud.label(x,y+378,"RESOURCES",14,GOLD,hud.bold)''').replace('y+373+i*32','y+405+i*32').replace('y+379+i*32','y+411+i*32')
s=s.replace('  draw_legend(a)','''  draw_legend(a)
  hud.label(x+380,y+44,"Dark areas are outside team sight",16,MUTED)''')
s=s.replace('  var hint=["Click to move","White arrow marks your position","White arrow marks your position","Click to pan   ·   Right-click to move the King"][a.role]','  var hint=["Click to move","Mouse look resumes when you close the map","Mouse look resumes when you close the map","Drag to pan   ·   Right-click to move the King"][a.role]')
s=s.replace('  hud.label(x+24,panel.end.y-24,hint,17,MUTED)','  hud.label(x+24,panel.end.y-24,"White arrow   /   You            "+hint,17,MUTED)')
open(p,'w').write(s)
