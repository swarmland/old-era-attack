from pathlib import Path
p=Path("hud.gd")
s=p.read_text().replace('  if b.id>=8 and b.hp==b.cap and b.k!="guard": continue','''  if b.has("gate") or b.has("royal"):
   if b.t!=a.t and (r in [0,3] or b.p.distance_to(a.p)<22.):
    var tag="Royal guard" if b.has("royal") else ("Gate tower" if sim.crowns[a.t].fort.ready else "Gate sealed")
    box(q.x-51,q.y-22,102,21,INK)
    label(q.x,q.y-6,tag,13,GOLD,bold,true)
  elif b.id>=8 and b.hp==b.cap and b.k!="guard": continue''')
s=s.replace('  label(33,565,"Click ground   ·   Esc cancels" if game.placement>=0 else ["+50% gold from mines","+50% wood from forests","+50% stone from quarries"][race],15,K.COLORS[race])','''  var guard_text="Reserve deployed" if sim.crowns[a.t].fort.reinforced else "J  +2 guards   60 gold / 80 stone"
  label(33,565,"Click ground   ·   Esc cancels" if game.placement>=0 else guard_text,14,K.COLORS[race])''')
a=s.index(' if sim.clock>115')
b=s.index(' if a.get("mark_end"',a)
s=s[:a]+''' var f=sim.crowns[a.t].fort
 var foe=sim.crowns[1-a.t].fort
 var title_text=["Settlement","Craft age","Steel age"][f.age]
 var goal_text="%d/2 sites    %d/%d supplies    %d/%d levels"%[mini(2,f.sites.size()),mini(sim.Fort.LOADS,f.supply),sim.Fort.LOADS,mini(sim.Fort.LEVELS,sim.Fort.levels(sim,a.t)),sim.Fort.LEVELS]
 var colour=GOLD
 title_text+="   ·   %d%%"%floori(100.*f.study/sim.Fort.RESEARCH)
 if f.ready:
  title_text="Assault"
  goal_text="Siege the keep or break the gate"
  if not sim.Fort.living(sim,foe.gate):
   var left=sim.Fort.guards(sim,1-a.t)
   goal_text="Enter the courtyard   ·   %d guards left"%left if left else "Enter and defeat the King"
  if r==3:
   goal_text="6   Train siege   ·   E   Target keep"
   if not sim.has(a.t,"armory") or not sim.has(a.t,"academy"): goal_text="Build an armory and university"
   elif f.held==0: goal_text="Hold a rich site for royal siege"
 elif f.sites.is_empty(): goal_text="Clear gold rings   ·   Q workers to gather" if r==3 else "Clear gold-ringed camps for villagers"
 if f.alarm>sim.clock:
  title_text="Castle attack"
  goal_text="B   Recall to defend the courtyard" if r!=3 else "F   Bring the army home"
  colour=Color("ffa078")
 frame(mid-246,146,492,36)
 label(mid-232,169,title_text,14,colour,bold)
 label(mid+72,169,goal_text,14,IVORY,bold,true)
 bar(mid-244,178,488,3,f.study/sim.Fort.RESEARCH,colour)
''' + s[b:]
s=s.replace('["Tide","Ember"][sim.winner]+" claimed the Vale"','["Tide","Ember"][sim.winner]+("   ·   Regicide" if sim.u[7-4*sim.winner].hp<=0 else "   ·   Siege victory")').replace('"The gold ring marks their palace. Press M to start play."','"Clear rich sites, then siege or storm the keep. M to start."')
p.write_text(s)
p=Path("tutorial.gd")
s=p.read_text().replace("To win, their palace must be gone and their King down.","Gather at rich sites and level up. Siege the keep or defeat the King.")
p.write_text(s)
p=Path("tactical_map.gd")
s=p.read_text().replace('  hud.label(x+380,y+44,hover_text if hover_text!="" else "Hover a site for yield and reserves",16,GOLD if hover_text!="" else MUTED,hud.bold)','''  var f=game.sim.crowns[a.t].fort
  var details="%d active sites   ·   Warrior + Wizard levels   %d/%d"%[f.held,game.sim.Fort.levels(game.sim,a.t),game.sim.Fort.LEVELS]
  if f.ready: details="Siege the keep or breach the gate, guards and King"
  hud.label(x+380,y+44,hover_text if hover_text!="" else details,16,GOLD if hover_text!="" else MUTED,hud.bold)''')
p.write_text(s)
p=Path('render_review.gd')
s=p.read_text().replace(' g.hud.visible=k.begins_with("play-")',' g.hud.visible=k.begins_with("play-")\n g.hud.atlas.expanded=k=="play-map"').replace(' g.queue_free()', ' await shot("play-map",3,Vector2(-81.,0),-.1,-PI/2,35.)\n g.queue_free()')
p.write_text(s)
