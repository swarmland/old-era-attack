exec(open('.tmp/repair/change.py').read().split("change('shooter")[0])
p=Path('world.gd')
s=p.read_text().replace('var models = {}','''var models = {}
# Rebuilt with the rendered frame, including instanced troops. The minimap
# still uses team sight independently of the current camera.
var label_units=[]
var fog_stamps={}''')
a=s.index('  for i in sight.observers.size():')
b=s.index('  fog_texture.update',a)
s=s[:a]+'''  for i in sight.observers.size():
   reveal_disk(Vector2i(sight.observers[i])+Isles.HALF,roundi(sqrt(sight.radii[i])))
'''+s[b:]
s=s.replace('func render(sim,me,dt):','''# Cache the exact integer disk for each sight radius. A masked blit clears
# only its interior, preserving holes from overlapping observers.
func reveal_disk(center:Vector2i,r:int):
 var stamp=fog_stamps.get(r)
 if not stamp:
  var side=2*r+1
  var mask=Image.create(side,side,false,Image.FORMAT_RGBA8)
  var blank=Image.create(side,side,false,Image.FORMAT_RGBA8)
  for j in range(-r,r+1):
   var w=int(sqrt(r*r-j*j))
   mask.fill_rect(Rect2i(r-w,j+r,2*w+1,1),Color.WHITE)
  stamp=[blank,mask]
  fog_stamps[r]=stamp
 fog.blit_rect_mask(stamp[0],stamp[1],Rect2i(Vector2i.ZERO,stamp[0].get_size()),center-Vector2i(r,r))

func render(sim,me,dt):
 label_units.clear()''')
a=s.index('  var model_key=b.k+str(variant)')
b=s.index('   variant+=2*b.lineage',a)
key=s[a:b]
s=s[:a]+'''  if b.k=="warrior" or b.k=="wizard":
'''+s[b:]
s=s.replace('  if not models.has(b.id):\n   if b.k=="tree":','  if not models.has(b.id):\n'+''.join(' '+l for l in key.splitlines(True))+'''   if b.k=="tree":''')
s=s.replace('   node.set_meta("variant",visual_variant)','''   node.set_meta("variant",visual_variant)
   if b.k in formation.TROOPS: node.set_meta("formation_key",model_key)''').replace('formation.add(model_key,','formation.add(n.get_meta("formation_key"),')
s=s.replace('  if not shown: continue\n  if b.k in sim.SITES:', '''  if not shown: continue
  label_units.append(b)
  if b.k in sim.SITES:''')
p.write_text(s)
change('hud.gd',''' for b in sim.u.values():
  if b.hp<=0 or not game.world.models.has(b.id): continue
  if not game.world.models[b.id].visible and not game.world.models[b.id].get_meta("instanced",false) and b.id!=a.id: continue''',''' for b in game.world.label_units:
  if b.hp<=0: continue''')
change('tactical_map.gd',''' for b in sites:
  var p=project(b.p)
  if expanded and filter_index>=0:
   if b.k!=sim.SITES[filter_index]: continue
  elif not b.rich and not assigned.has(b.id) and b.k!="water":
   if not expanded: continue
   if b.k=="tree" and p.distance_to(hud.pointer)>48.: continue''',''' for b in sites:
  var filtered=expanded and filter_index>=0
  if filtered and b.k!=sim.SITES[filter_index]: continue
  var ordinary=not filtered and not b.rich and not assigned.has(b.id) and b.k!="water"
  if ordinary and not expanded: continue
  var p=project(b.p)
  if ordinary and b.k=="tree" and p.distance_to(hud.pointer)>48.: continue''')
change('test_graphics.gd',' var m=g.sim\n shooter_art',''' var m=g.sim
 world.fog.fill(Color.WHITE)
 world.reveal_disk(Vector2i(1,1),4)
 world.reveal_disk(Vector2i(7,1),4)
 check(world.fog.get_pixel(0,0).a==0 and world.fog.get_pixel(1,5).a==0,"Fog stamp clips at map edge and includes radius")
 check(world.fog.get_pixel(3,3).a==0 and world.fog.get_pixel(4,4).a==1,"Overlapping vision leaves no square corners or seams")
 shooter_art''')
change('test_graphics.gd',' check(not soldier.visible',' check(not world.label_units.has(ally),"Offscreen troops leave the HUD label list")\n check(not soldier.visible')
change('test_graphics.gd',' check(soldier.get_meta',' check(world.label_units.has(ally),"Instanced troops return to the HUD label list")\n check(soldier.get_meta')
