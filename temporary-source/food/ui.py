exec(open('.tmp/food/patch.py').read().split("edit('kingdoms'")[0])
edit('world',[('"crags","hoard"]','"crags","hoard","grain","wheat"]'),
 ('   node.set_meta("variant",variant)','''   if b.k=="farm":
    mesh_node(kit.wheat0,Vector3.UP*.23,node).name="Wheat"
   elif b.k=="villager":
    mesh_node(kit.grain0,Vector3(0,1.18,-.36),node).name="Grain"
   node.set_meta("variant",variant)'''),
 ('  if b.k in sim.SITES: continue\n  var goal','''  if b.k=="villager": n.get_node("Grain").visible=b.cargo>0
  if b.k=="farm":
   var height=1. if b.crop>0 else (.52 if b.wet else .14)
   n.get_node("Wheat").scale.y=height
  if b.k in sim.SITES: continue
  var goal''')])
edit('game',[('  if e.keycode==KEY_U:', '''  if e.keycode==KEY_Y and not atlas.expanded:
   placement=20+sim.Pop.FIELD
   return
  if e.keycode==KEY_U:'''),('if e.button_index==1: issue(placement,world.point(e.position))','if e.button_index==1: issue(sim.Pop.BUILD if placement==20+sim.Pop.FIELD else placement,world.point(e.position))')])
edit('hud',[('func sidebar_click(p,role):','''func town_panel(a,sim):
 var x=size.x-358
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var cap=sim.Pop.capacity(sim,a.t)
 var plots=sim.Pop.plots(town)
 var farms=0
 var cargo=0
 var farmers=0
 for b in sim.u.values():
  if b.t!=a.t or b.hp<=0: continue
  if b.k=="farm": farms+=1
  if b.k=="villager":
   cargo+=b.cargo
   if sim.u.has(b.job) and sim.u[b.job].k=="farm": farmers+=1
 var low=town.food<n
 var warn=Color("ff9368")
 var aqua=Color("75deea")
 var status="Growing"
 var rate=sim.Pop.rate(town,n)
 if low: status="Famine risk   ·   Q a farm"
 elif n>=sim.Pop.LIMIT: status="Population full"
 elif n>=cap: status="Capture rich water" if cap==15+45*town.claims else "Collect more water"
 elif rate<=0.: status="Need a food surplus"
 else: status="Next resident in %ds"%ceili((1.-town.progress)/rate)
 frame(x,263,338,205)
 label(x+15,291,"Population",21,IVORY,title)
 label(x+134,291,"%d / %d"%[n,cap],19,aqua if n<cap else GOLD,bold)
 label(x+246,290,"%d idle"%town.idle,15,FAINT,bold)
 bar(x+16,302,306,5,town.progress,TEAMS[a.t])
 label(x+16,327,status,15,warn if low else GOLD,bold)
 label(x+221,327,"Meal in %ds"%ceili(maxf(0.,town.meal-sim.clock)),14,FAINT)
 label(x+16,352,"Food   %d / %d needed"%[town.food,n],15,warn if low else IVORY,bold)
 label(x+215,352,"+%d in transit"%cargo,14,GOLD if cargo else FAINT)
 label(x+16,376,"Water sites   %d"%town.claims,15,aqua,bold)
 label(x+166,376,"Irrigation   %d / %d"%[mini(plots,farms),farms],15,warn if farms>plots else IVORY,bold)
 label(x+16,399,"%d farmers   ·   Q on farm to assign one"%farmers,14,FAINT)
 box(x+12,410,314,45,Color("35474e") if game.placement==20+sim.Pop.FIELD or Rect2(x+12,410,314,45).has_point(get_local_mouse_position()) else PANEL)
 keycap(x+23,421,"Y")
 label(x+59,439,"Build farm",17,IVORY,bold)
 label(x+170,438,"45 wood   ·   3 water",14,GOLD,bold)

func sidebar_click(p,role):
 if role==3 and Rect2(size.x-358,263,338,205).has_point(p):
  if Rect2(size.x-346,410,314,45).has_point(p): game.placement=20+game.sim.Pop.FIELD
  return true'''),
 ('  command_panel(a,sim)','  command_panel(a,sim)\n  town_panel(a,sim)'),
 (' var row=0\n for caller',' var row=0\n for caller'),
 (' for j in sim.feed.size():',' var offset=212 if a.role==3 else 0\n for j in sim.feed.size():'),
 ('var y=267+j*34','var y=267+offset+j*34'),('var y=373+row*32','var y=373+offset+row*32'),('chat_top=375+32*row','chat_top=375+offset+32*row'),
 ('  if b.job==-2:\n   box','''  if b.k=="farm" and b.t==a.t and r==3:
   var text="%d grain"%b.crop if b.crop else ("Growing" if b.wet else "Dry field")
   box(q.x-50,q.y-23,100,22,INK)
   label(q.x,q.y-7,text,14,GOLD if b.crop else IVORY,bold,true)
  elif b.job==-2:
   box'''),
 ('   var site=sim.Vale.closest(sim,game.aim_point())\n   if site:', '''   var site=sim.Vale.closest(sim,game.aim_point())
   var farm=sim.Pop.field_at(sim,a.t,game.aim_point())
   if farm:
    frame(mid-268,bottom-249,536,43)
    label(mid,bottom-221,"Q   Assign farmer   ·   3 water per 20 grain   ·   Deliver to castle",15,GOLD,bold,true)
   elif site:''')])
edit('tactical_map',[('   if expanded and unit.p.distance_to(sim.u[unit.job].p)>Vale.GATHER_RANGE:', '''   if expanded and unit.cargo>0:
    hud.draw_dashed_line(project(unit.p),project(unit.drop),GOLD,2.,5.)
   elif expanded and unit.p.distance_to(sim.u[unit.job].p)>Vale.GATHER_RANGE:'''),('  if b.job==-2:\n   hud.diamond','''  if b.k=="farm":
   disc(p,8*s,INK)
   ring(p,7*s,c,1.5)
   for dx in [-3,0,3]:
    line(p+Vector2(dx,3)*s,p+Vector2(dx,-3)*s,GOLD,1.6)
   tag(p,"Farm   ·   %d grain   ·   %d assigned"%[b.crop,assigned.get(b.id,0)])
   continue
  if b.job==-2:
   hud.diamond''')])
