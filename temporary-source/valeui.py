p='game.gd'
s=open(p).read().replace('  if e.keycode==KEY_TAB:', '''  if e.keycode==KEY_Q and atlas.expanded:
   var cursor=get_viewport().get_mouse_position()
   if atlas.bounds.has_point(cursor): issue(12 if e.shift_pressed else 0,atlas.unproject(cursor))
   return
  if e.keycode==KEY_TAB:''')
open(p,'w').write(s)
p='tactical_map.gd'
s=open(p).read().replace('const EXTENT=', 'const Vale=preload("res://vale.gd")\nconst EXTENT=')
s=s.replace('   var p=(Vector2(x,y)/8.-EXTENT*.5).abs()', '   var raw=Vector2(x,y)/8.-EXTENT*.5\n   var p=raw.abs()')
s=s.replace('   if town<9.5:', '''   var flank=absf(p.y-Vale.trail_z(p.x))
   if p.x<33 and flank<1.6+n*.27:
    c=Color("ac8c5f") if flank<1.16 else Color("715e42")
   var stream=absf(raw.x-Vale.river_x(raw.y))
   if stream<2.85+n*.22:
    c=Color("90c8ae") if stream>2.2 else Color("207793")
    if stream<1.2: c=Color("23607e")
    if absf(p.y-15.)<Vale.FORD: c=Color("84b4a6") if x%7<2 else Color("c6bb92")
   if p.x<4.5 and p.y<Vale.BRIDGE:
    c=Color("c39256") if x%4 else Color("856246")
    if p.y>2.53: c=Color("ffe3a6")
   if town<9.5:''')
s=s.replace(' for b in sites:\n  var p=project(b.p)',''' var assigned={}
 if a.role==3:
  for unit in sim.u.values():
   if unit.k!="villager" or unit.t!=a.t or unit.hp<=0 or not sim.u.has(unit.job): continue
   assigned[unit.job]=assigned.get(unit.job,0)+1
   if expanded and unit.p.distance_to(sim.u[unit.job].p)>Vale.GATHER_RANGE:
    hud.draw_dashed_line(project(unit.p),project(sim.u[unit.job].p),Color("90f2dfca"),1.5,5.)
 var trees=[]
 for b in sites:
  var p=project(b.p)''')
s=s.replace('  if expanded:\n   disc(p,14 if i!=1 else 10,Color("041c2566"))\n   if i!=1: ring(p,15,Color(RESOURCE_COLORS[i],.53))\n  resource(p,i,s*(.85 if i==1 else 1.))\n  tag(p,["Gold mine","Forest","Stone","Water"][i])','''  if i==1 and not expanded and not b.rich and not assigned.has(b.id):
   var near=false
   for tree in trees:
    if tree.distance_to(p)<13: near=true
   if near: continue
   trees.append(p)
  var known=assigned.has(b.id) or sim.seen(b.p,a.t)
  var empty=known and b.stock==0
  if b.rich:
   disc(p,12*s,INK)
   ring(p,10.5*s,GOLD,1.9)
   if known and Vale.guarded(sim,b): hud.diamond(p.x+8*s,p.y-8*s,4*s,GUARD)
  elif expanded and i!=1:
   disc(p,14,Color("041c2566"))
   ring(p,15,Color(RESOURCE_COLORS[i],.53))
  if empty:
   ring(p,6*s,MUTED,1.5)
   hud.draw_arc(p,6*s,-PI/2,TAU*clampf(1.-(b.ready_at-sim.clock)/Vale.REST,0.,1.)-PI/2,24,WATER,2.)
  else: resource(p,i,s*(.85 if i==1 else 1.))
  if assigned.has(b.id): ring(p,13*s if b.rich else 9*s,Color("70ffed"),2.)
  tag(p,Vale.description(sim,b,a.t,assigned.get(b.id,0),known) if expanded else "")''')
s=s.replace('  hud.label(x+39,y+411+i*32,["Gold","Wood","Stone","Water"][i],17,PAPER)','''  hud.label(x+39,y+411+i*32,Vale.RESOURCES[i],17,PAPER)
 ring(Vector2(x+13,y+533),10,GOLD,2)
 hud.label(x+39,y+539,"Rich site   +6 per trip",16,GOLD)
 hud.diamond(x+13,y+562,6,GUARD)
 hud.label(x+39,y+568,"Clear guards first",15,MUTED)''')
s=s.replace('  hud.label(x+380,y+44,"Dark areas are outside team sight",16,MUTED)','''  hud.label(x+380,y+44,hover_text if hover_text!="" else "Hover a site for yield and reserves",16,GOLD if hover_text!="" else MUTED,hud.bold)''')
s=s.replace('"Drag to pan   ·   E march   ·   Shift+E guard"','"Drag to pan   ·   Q gather   ·   Shift+Q one   ·   E march"').replace('  hud.label(bounds.end.x-116,panel.end.y-24,hover_text,17,GOLD,hud.bold,true)','  hud.label(panel.end.x-24-311,panel.end.y-24,"Trails  +12%     /     River  −38%",16,MUTED)')
open(p,'w').write(s)
p='hud.gd'
s=open(p).read().replace('  if b.k in sim.SITES: continue','''  if b.k in sim.SITES:
   if r==3 and not atlas.expanded and game.placement<0 and (b.rich or b.k!="tree"):
    var at=cam.unproject_position(game.world.pos(b.p,3.7))
    if at.y>83 and at.y<bottom-145 and at.x>280 and (at.x<size.x-365 or at.y>260):
     var index=sim.SITES.find(b.k)
     var known=sim.seen(b.p,a.t)
     box(at.x-18,at.y-18,36,36,INK)
     draw_rect(Rect2(at.x-18,at.y-18,36,36),GOLD if b.rich else FAINT,false,1.5)
     atlas.resource(at,index,1.32)
     if known:
      bar(at.x-17,at.y+15,34,3,float(b.stock)/b.capacity,atlas.RESOURCE_COLORS[index])
      if sim.Vale.guarded(sim,b): diamond(at.x+17,at.y-15,6,TEAMS[2])
   continue''')
s=s.replace(' sidebar(a,sim)\n events(sim,a)',''' sidebar(a,sim)
 events(sim,a)
 if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:
  var cursor=get_local_mouse_position()
  if cursor.x>280 and cursor.y<bottom-138:
   var site=sim.Vale.closest(sim,game.aim_point())
   if site:
    var workers=0
    for unit in sim.u.values():
     if unit.k=="villager" and unit.hp>0 and unit.t==a.t and unit.job==site.id: workers+=1
    var caption=sim.Vale.description(sim,site,a.t,workers,workers>0 or sim.seen(site.p,a.t))
    frame(mid-268,bottom-249,536,43)
    label(mid,bottom-221,caption,16,GOLD,bold,true)
 if sim.Vale.submerged(a.p) and a.hp>0 and not atlas.expanded:
  box(mid-109,218,218,31,INK)
  label(mid,239,"River   ·   −38% speed",16,Color("93e3ff"),bold,true)''')
open(p,'w').write(s)
