p='world.gd'
s=open(p).read().replace('const REALMS=', '''const FIGHTERS=["warrior","sun_knight","stonewarden","reaver"]
var champion
var featured=-1
const REALMS=''').replace('"8ea5b6":"ce834d"}]', '''"8ea5b6":"ce834d"},
 {"ffb733":"c478fc","bc743a":"824589","46526a":"473253","8ea5b6":"a7ba86","1e2a40":"282036"}]''')
s=s.replace('  for variant in (6 if k in REALMS else 3):','  for variant in (2 if k in FIGHTERS else (6 if k in REALMS else 3)):').replace('   var parts = {}','   if k in FIGHTERS: race=FIGHTERS.find(k)\n   var parts = {}')
s=s.replace('  var model_key=b.k+str(variant)','''  var model_key=b.k+str(variant)
  if b.k=="warrior":
   model_key=FIGHTERS[b.lineage]+str(b.t)
   variant+=2*b.lineage''').replace('   if b.k in REALMS and b.k!="siege":','   if b.k=="warrior": node.scale*=fighter_size(b.lineage)\n   if b.k in REALMS and b.k!="siege":')
s=s.replace('func sparks(parent,c,r):','''func fighter_size(race):
 return [Vector3.ONE,Vector3(.94,1.07,.94),Vector3(1.18,.84,1.18),Vector3(1.12,1.04,1.12)][race]

func showcase(race,team,time):
 if champion: champion.visible=race>=0
 if race<0: return
 if featured!=race*2+team:
  featured=race*2+team
  if champion: champion.queue_free()
  champion=Node3D.new()
  cam.add_child(champion)
  var key=FIGHTERS[race]+str(team)
  for suffix in ["","-1","1"]:
   var piece=mesh_node(kit[key+suffix],Vector3.ZERO,champion)
   piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   piece.scale=fighter_size(race)
  for j in 3:
   var base=CylinderMesh.new()
   base.radial_segments=12
   base.top_radius=1.06+j*.045
   base.bottom_radius=base.top_radius+.04
   base.height=[.1,.04,.14][j]
   base.material=mat([Color("32435a"),preload("res://warrior.gd").COLORS[race],Color("142539")][j])
   var disc=mesh_node(base,Vector3.DOWN*[.05,.12,.21][j],champion)
   disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var viewport_size=get_viewport().get_visible_rect().size
 var anchor=Vector2(viewport_size.x*.5+266,(viewport_size.y-334)*.78)
 champion.global_position=cam.project_position(anchor,4.)
 champion.scale=Vector3.ONE*.82
 champion.rotation=Vector3(.18,-.62+.32*sin(time*.63),0)

func sparks(parent,c,r):''')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace(' world.render(sim,me,dt)',' world.showcase(warrior_race if me<0 and pick==0 else -1,side,elapsed)\n world.render(sim,me,dt)')
open(p,'w').write(s)
p='hud.gd'
s=open(p).read().replace('  if i>=11 and game.pick==1:', '  if i>=11 and game.pick==0: game.warrior_race=i-11\n  elif i>=11 and game.pick==1:').replace('const K=','const W=preload("res://warrior.gd")\nconst K=').replace(' var c=K.COLORS[race]',' var c=W.COLORS[race]')
s=s.replace(' draw_set_transform(Vector2.ZERO)\n\nfunc race_picker()', '''  3:
   for i in [-1,1]:
    draw_polyline(PackedVector2Array([Vector2(12*i,-11),Vector2(10*i,0),Vector2(3*i,7),Vector2(0,-4)]),c,3,true)
   diamond(0,10,3,c)
 draw_set_transform(Vector2.ZERO)

func warrior_picker():
 var race=game.warrior_race
 var x=(size.x+532)/2.-418
 var y=size.y-326
 var col=W.COLORS[race]
 frame(x,y,836,300)
 label(x+22,y+34,"03    CHOOSE YOUR WARRIOR",15,GOLD,bold)
 label(x+521,y+34,"Personal choice   /   No mana cost",16,FAINT)
 for i in 4:
  var bx=x+21+i*201
  var c=W.COLORS[i]
  var rect=Rect2(bx,y+51,191,76)
  buttons.append([rect,11+i])
  var chosen=i==race
  draw_rect(rect,c.darkened(.75 if chosen else .85) if chosen or rect.has_point(get_local_mouse_position()) else PANEL)
  draw_rect(rect,c if chosen else Color("405261"),false,2 if chosen else 1)
  crest(Vector2(bx+30,y+88),i,.96)
  label(bx+59,y+84,W.NAMES[i],21,c if chosen else IVORY,title)
  label(bx+59,y+109,W.TITLES[i],16,IVORY if chosen else FAINT)
  if chosen: diamond(bx+175,y+65,5,c)
 for i in 4:
  var bx=x+23+(i%2)*400
  var by=y+156+int(i/2)*53
  label(bx,by,["Q","E","F","R"][i]+"    "+W.SKILLS[race][i],16,col,bold)
  label(bx+162,by,str(W.TIMES[race][i])+"s",15,FAINT)
  label(bx,by+21,W.DETAILS[race][i],16,IVORY)
 box(x+19,y+249,798,36,col.darkened(.85))
 for i in 3: diamond(x+36+i*13,y+267,5,col)
 label(x+82,y+273,"3 basic hits empower Q",16,col,bold)
 label(x+308,y+273,W.BONUS[race],16,IVORY)

func race_picker()''')
s=s.replace(' if game.pick in [0,2]:\n  var names = ["Vanguard","Sun knight"] if game.pick==0 else ["Grove sage","Archon"]',' if game.pick==0:\n  warrior_picker()\n  return\n if game.pick==2:\n  var names = ["Grove sage","Archon"]')
s=s.replace('  return Rect2(18,78,259,192).has_point(p)','  return Rect2(18,78,259,452 if game.sim.u[game.me].points>0 else 366).has_point(p)')
s=s.replace('const S=preload','''func warrior_display(a,sim):
 var col=W.COLORS[a.lineage]
 var y=371 if a.points>0 else 282
 var full=a.momentum==W.MAX_STACKS
 frame(18,y,259,159)
 crest(Vector2(49,y+34),a.lineage,.95)
 label(80,y+32,W.TITLES[a.lineage],22,col,title)
 label(80,y+53,"Q empowered" if full else "Momentum",16,IVORY,bold)
 for i in 3: box(34+77*i,y+69,72,8,col if i<a.momentum else Color("33495b"))
 if a.momentum>0: bar(34,y+82,226,3,(a.expires-sim.clock)/W.WINDOW,col)
 label(33,y+107,"3 basic hits   /   6s to refresh",15,FAINT)
 label(33,y+129,W.BONUS[a.lineage],14,col if full else IVORY,bold)
 if a.frenzy>sim.clock: label(33,y+150,"Frenzy   %.1fs"%(a.frenzy-sim.clock),15,col,bold)
 elif a.shield>0: label(33,y+150,"Shield   %.1fs"%a.shield,15,col,bold)
 elif a.empowered_until>sim.clock: label(33,y+150,"Empowered "+W.SKILLS[a.lineage][0],15,col,bold)
 else: label(33,y+150,"Hover a skill for details",14,FAINT)
 for j in 4:
  if Rect2(size.x*.5-116+151*j,size.y-125,144,69).has_point(get_local_mouse_position()):
   frame(size.x*.5-56,size.y-237,535,43)
   label(size.x*.5+211,size.y-210,W.DETAILS[a.lineage][j]+"    /    "+str(W.TIMES[a.lineage][j])+"s",17,IVORY,body,true)

const S=preload''')
s=s.replace(' if r==1: shooter_display(a,sim)',' if r==0: warrior_display(a,sim)\n if r==1: shooter_display(a,sim)')
s=s.replace('  if b.id>=8 and b.hp==b.cap','''  if b.id==a.target and r==0:
   draw_arc(cam.unproject_position(game.world.pos(b.p,.1)),30,0,TAU,44,TEAMS[1],2.5,true)
  if b.get("slow_until",0.)>sim.clock: diamond(q.x+44,q.y-8,6,Color("95ccff"))
  if b.id>=8 and b.hp==b.cap''')
s=s.replace('  if racial: hue=','  if r==0 and j==0 and a.momentum==3: hue=W.COLORS[a.lineage]\n  if racial: hue=').replace('  box(x,bottom-57','  if r==0: duration=W.TIMES[a.lineage][j]\n  box(x,bottom-57').replace('  if racial: skill=', '  if r==0: skill=W.SKILLS[a.lineage][j]\n  if racial: skill=')
open(p,'w').write(s)
