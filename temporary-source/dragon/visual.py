from pathlib import Path
p=Path('world.gd')
s=p.read_text().replace('if k=="golem": return 0.', 'if k in ["golem","crags"]: return 0.').replace('"cottage","guildhall","curtain","belfry"]','"cottage","guildhall","curtain","belfry","dragon","crags"]')
s=s.replace('   if kit.has(model_key+"-1"):', '''   if b.k in ["dragon","whelp"]:
    node=Node3D.new()
    add_child(node)
    node.position=pos(b.p)
    var body=mesh_node(kit.dragon0,Vector3.ZERO,node)
    body.name="Body"
    for side in [-1,1]:
     var hinge=Node3D.new()
     hinge.name="Left" if side<0 else "Right"
     hinge.position=Vector3(side,2.48,0)
     body.add_child(hinge)
     mesh_node(kit["dragon0"+str(side*7)],-hinge.position,hinge)
    if b.k=="whelp": body.scale*=.21
   elif kit.has(model_key+"-1"):''')
s=s.replace('  if n is Gait:\n   var footfall=', '''  if b.k in ["dragon","whelp"]:
   var body=n.get_node("Body")
   var small=b.k=="whelp"
   var flap=sin(sim.clock*(8. if small else (3.6 if sim.raid.angry else 1.8))+b.id)
   body.position.y=sim.Dragon.height(b,sim.clock)-.48 if small else 0.
   body.rotation.x=-.055*flap if not small else .12
   var sweep=flap*(.74 if small else .17)
   body.get_node("Left").rotation.z=-sweep
   body.get_node("Right").rotation.z=sweep
   body.material_overlay=overlay
  elif n is Gait:
   var footfall=''')
p.write_text(s)
p=Path('landscape.gd')
s=p.read_text().replace(' crossings(world)',' world.mesh_node(world.kit.crags2,Vector3(0,-.2,-63.))\n crossings(world)')
p.write_text(s)
p=Path('tactical_map.gd')
s=p.read_text().replace('   if stream<2.85+n*.22:', '''   if raw.y< -32 and p.x<20.:
    c=c.lerp(Color("805038"),1.-smoothstep(11.,19.,raw.distance_to(Vector2(0,-46.))))
    if p.y>54.+n*3.: c=Color("695b51")
   if raw.y>=-32. and stream<2.85+n*.22:''')
s=s.replace(' var shrine=sim.shrine',''' var den=project(sim.Dragon.DEN)
 var raid=sim.raid
 var ready=sim.Dragon.awake(sim)
 var fire=sim.Dragon.FIRE if ready else Color("d6ae88")
 var wait=ceili(maxf(0.,raid.opens-sim.clock))
 var status="Veyra   ·   Awake" if ready else "Veyra   ·   %02d:%02d"%[int(wait/60),wait%60]
 if raid.until>sim.clock: status="Scale   ·   "+("Tide" if raid.owner==0 else "Ember")
 disc(den,12*s,INK)
 ring(den,12*s,fire,1.6)
 poly(den,[-10,-6,-3,-3,0,-7,3,-3,10,-6,6,2,3,1,0,8,-3,1,-6,2],fire,s)
 if expanded:
  ring(den,sim.Dragon.RADIUS*scale,Color(fire,.42),1.5)
  hud.box(den.x-82,den.y-48,164,24,INK)
  hud.label(den.x,den.y-31,status,15,fire,hud.bold,true)
 tag(den,"Dragon   ·   Hoard and 5 min of team armor")
 var shrine=sim.shrine''').replace(' for b in actors:\n  var p=', ' for b in actors:\n  if b.k=="dragon": continue\n  var p=')
p.write_text(s)
p=Path('hud.gd')
s=p.read_text().replace(' if sim.shrine_open():\n  bar(x+5', ' if sim.shrine_open():\n  bar(x+5')
s=s.replace(' for j in sim.feed.size():',''' var raid=sim.raid
 var near_den=a.p.distance_to(sim.Dragon.DEN)<22. or (a.role==3 and game.focus.distance_to(sim.Dragon.DEN)<22.)
 if sim.Dragon.awake(sim) and near_den and game.world.in_sight(sim.Dragon.DEN):
  var dragon=sim.u[raid.id]
  frame(mid-231,94,462,46)
  var move="Enraged" if raid.angry else "Dragon"
  if not raid.fight: move="Approach to engage"
  if a.p.distance_to(sim.Dragon.DEN)>sim.Dragon.RADIUS and a.role!=3: move="Move closer"
  label(mid-214,119,"VEYRA   /   "+move,15,sim.Dragon.FIRE,bold)
  label(mid+216,119,"%d HP   ·   %d hatchlings"%[ceili(dragon.hp),raid.brood.size()],15,GOLD,bold,false)
  bar(mid-215,127,430,7,dragon.hp/dragon.cap,sim.Dragon.FIRE)
 elif raid.until>sim.clock or sim.Dragon.awake(sim) or raid.opens-sim.clock<=30.:
  var text="Veyra awake   ·   North mines"
  var tone=sim.Dragon.FIRE
  if raid.until>sim.clock:
   var left=ceili(raid.until-sim.clock)
   text=("Dragon Scale  +20% armor" if raid.owner==a.t else "Enemy Dragon Scale")+"   %d:%02d"%[int(left/60),left%60]
   tone=TEAMS[raid.owner]
  elif not sim.Dragon.awake(sim): text="Dragon wakes in %ds"%ceili(raid.opens-sim.clock)
  frame(mid-168,218,336,30)
  label(mid,239,text,15,tone,bold,true)
 for j in sim.feed.size():''')
s=s.replace('  if b.has("camp") and b.kind!=4: p.y=3.6','  if b.k=="dragon": continue\n  if b.k=="whelp": p.y=sim.Dragon.height(b,sim.clock)+.98\n  if b.has("camp") and b.kind!=4: p.y=3.6').replace('b.hp==b.cap and b.k!="guard"','b.hp==b.cap and b.k not in ["guard","whelp"]')
s=s.replace('label(mid+216,119','label(mid+117,119').replace('raid.brood.size()],15,GOLD,bold,false)','raid.brood.size()],15,GOLD,bold,true)')
s=s.replace(' if sim.Vale.submerged(a.p) and a.hp>0 and not atlas.expanded:', ' if sim.Vale.submerged(a.p) and a.hp>0 and not atlas.expanded and sim.raid.opens-sim.clock>30. and sim.raid.until<=sim.clock:')
p.write_text(s)
p=Path('render_review.gd')
s=p.read_text().replace(' g.pitch=pitch',''' if "dragon" in k:
  g.sim.clock=g.sim.Dragon.WAKE
  g.sim.Dragon.update(g.sim)
  g.sim.Dragon.provoke(g.sim)
  g.sim.u[g.sim.raid.id].face=0.
  g.sim.u[role].face=PI
  g.sim.shrine.opens=g.sim.clock+20.
 g.pitch=pitch''').replace(' await shot("crossing"', ''' await shot("dragon",2,Vector2(1,-35),-.14,0.)
 await shot("play-dragon",1,Vector2(0,-33),.14,0.)
 await shot("play-dragon-map",3,Vector2(-81.,0),-.1,-PI/2,35.)
 await shot("crossing"''').replace('k=="play-map"','k in ["play-map","play-dragon-map"]')
p.write_text(s)
