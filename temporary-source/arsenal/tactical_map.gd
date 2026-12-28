extends RefCounted
const Roster=preload("res://roster.gd")

# Same north-up coordinates and extents as the visibility texture.
const Vale=preload("res://vale.gd")
const EXTENT=Vale.EXTENT
const INK=Color("091622")
const GOLD=Color("eac17b")
const PAPER=Color("fff4d9")
const MUTED=Color("afc5c5")
const STONE=Color("c1c5db")
const WATER=Color("59c6ff")
const TREES=Color("8ccd7a")
const ORE=Color("ffd263")
const GUARD=Color("e7a1ff")
const RESOURCE_COLORS=[ORE,TREES,STONE,WATER]
var expanded=false
var terrain: ImageTexture
var bounds=Rect2()
var panel=Rect2()
var scale=1.
var hud
var game
var hover_text=""
var hover_distance=INF

func _init(owner):
 hud=owner
 terrain=make_terrain()

func make_terrain():
 # Bake a shaded relief map once. Sites and units stay live above this layer.
 var img=Image.create(864,496,false,Image.FORMAT_RGB8)
 var noise=FastNoiseLite.new()
 noise.frequency=.013
 noise.fractal_octaves=4
 noise.seed=73
 var colors=[Color("24453f"),Color("2b5249"),Color("31594d"),Color("385e4f"),Color("466651"),Color("546f52"),Color("667a55")]
 for y in 496:
  for x in 864:
   var raw=Vector2(x,y)/4.-EXTENT*.5
   var p=raw.abs()
   var n=noise.get_noise_2d(x,y)
   var contour=clampf(3.+n*5.,0.,6.9)
   var c=colors[int(contour)]
   if fmod(contour,1.)<.06: c=c.lightened(.045)
   var border=minf(106.-p.x,61.-p.y)
   if absf(p.y-2.7-n*.4)<.18 and p.x<85.: c=c.lightened(.16)
   if border<2.5+n*1.6: c=c.darkened(.32)
   if border<.45+n*.85: c=Color("234457")
   var town=Vector2(p.x-86.,p.y*.87).length()
   if p.y<2.5+n*.4 and p.x<88:
    c=Color("887753") if p.y<1.85 else Color("554e39")
    if p.y<.16 and x%16<7: c=Color("d6be88")
   var flank=absf(p.y-Vale.trail_z(p.x))
   if p.x<67 and flank<1.6+n*.27:
    c=Color("ac8c5f") if flank<1.16 else Color("715e42")
   var stream=absf(raw.x-Vale.river_x(raw.y))
   if raw.y< -32 and p.x<20.:
    c=c.lerp(Color("805038"),1.-smoothstep(11.,19.,raw.distance_to(Vector2(0,-46.))))
    if p.y>54.+n*3.: c=Color("695b51")
   if raw.y>=-32. and stream<2.85+n*.22:
    c=Color("90c8ae") if stream>2.2 else Color("207793")
    if stream<1.2: c=Color("23607e")
    if absf(p.y-15.)<Vale.FORD: c=Color("84b4a6") if x%7<2 else Color("c6bb92")
   if p.x<4.5 and p.y<Vale.BRIDGE:
    c=Color("c39256") if x%4 else Color("856246")
    if p.y>2.53: c=Color("ffe3a6")
   if town<9.5:
    c=Color("6b674e") if town<8.8 else Color("af9762")
    if absf(town-6.8)<.16: c=Color("98845a")
    if town<6.6 and p.y<5.6 and absf(p.x-86.)<4.8: c=Color("544d40")
    if absf(p.x-86.)<.76 or p.y<.76: c=Color("907d57")
   if (absf(p.y-9.)<.57 and absf(p.x-86.)<=12.) or (absf(p.x-98.)<.57 and p.y<=9.) or (absf(p.x-74.)<.57 and p.y<=9. and p.y>=3.): c=Color("e8d2ae")
   img.set_pixel(x,y,c.lightened(.045+n*.065))
 img.generate_mipmaps()
 return ImageTexture.create_from_image(img)

func layout():
 var s=hud.size
 scale=1.5
 if expanded:
  scale=minf((s.x-390.)/EXTENT.x,(s.y-234.)/EXTENT.y)
  panel=Rect2((s-Vector2(EXTENT.x*scale+292,EXTENT.y*scale+130))*.5,Vector2(EXTENT.x*scale+292,EXTENT.y*scale+130))
  bounds=Rect2(panel.position+Vector2(24,70),EXTENT*scale)
 else:
  panel=Rect2(s.x-358,18,338,235)
  bounds=Rect2(panel.position+Vector2(7,42),EXTENT*scale)

func project(p):
 return bounds.get_center()+p*scale

func unproject(pixel):
 return (pixel-bounds.get_center())/scale

func poly(p,coords,c,s=1.):
 var points=PackedVector2Array()
 for i in range(0,coords.size(),2):
  points.append(p+Vector2(coords[i],coords[i+1])*s)
 hud.draw_colored_polygon(points,c)

func disc(p,r,c):
 hud.icons.stamp(hud,"dot" if r<4. else "disc",p,c,r*4./3.)

func ring(p,r,c,w=1.):
 hud.icons.ring(hud,p,r,c,w)

func line(p,q,c,w=1.):
 hud.draw_line(p,q,c,w,true)

func tag(p,text):
 if not expanded: return
 var d=p.distance_to(hud.get_local_mouse_position())
 if d<18 and d<hover_distance:
  hover_text=text
  hover_distance=d

func resource(p,i,s):
 var c=RESOURCE_COLORS[i]
 match i:
  0:
   hud.diamond(p.x,p.y,8*s,INK)
   hud.diamond(p.x,p.y,6*s,c)
   hud.diamond(p.x,p.y,2*s,Color("ac6529"))
  1:
   poly(p,[-7,6,-4,0,-6,0,0,-10,6,0,4,0,7,6],INK,s)
   poly(p,[-5,5,-2,-1,-4,-1,0,-7,4,-1,2,-1,5,5],c,s)
   poly(p,[0,-7,4,-1,2,-1,5,5,0,5],Color("399467"),s)
  2:
   poly(p,[-10,6,-2,-8,2,-2,5,-5,11,6],INK,s)
   poly(p,[-7,5,-2,-5,4,5],c,s)
   poly(p,[1,5,5,-2,9,5],Color("889ebd"),s)
  3:
   disc(p,6*s,INK)
   poly(p,[-4,0,0,-7,4,0],c,s)
   disc(p+Vector2.DOWN*s,4*s,c)
   disc(p+Vector2(-1,2)*s,1.3*s,PAPER)

func castle(p,c,s):
 disc(p,11*s,INK)
 ring(p,10.5*s,c,1.6)
 poly(p,[-7,-5,-4,-5,-4,-2,-2,-2,-2,-7,2,-7,2,-2,4,-2,4,-5,7,-5,6,6,2,6,2,2,-2,2,-2,6,-6,6],c,s)

func champion(p,c,role,s):
 disc(p,7*s,INK)
 if role==3:
  ring(p,7*s,c,1.6)
  poly(p,[-5,-3,-2,0,0,-5,2,0,5,-3,4,4,-4,4],GOLD,s)
 else:
  ring(p,7*s,c,2.)
  match role:
   0:
    line(p+Vector2(-5,5),p+Vector2(5,-5),c,2.7)
    line(p+Vector2(-5,-1),p+Vector2(1,5),c,2.)
   1:
    ring(p,4.5,c,1.4)
    for j in 4:
     var d=Vector2.from_angle(j*PI*.5)
     line(p+d*2.5,p+d*7,c,1.6)
   2:
    poly(p,[0,-8,2,-2,7,0,2,2,0,8,-2,2,-7,0,-2,-2],c)

func view(a):
 var world=game.world
 if a.role in [0,3]:
  var corner1=world.point(Vector2.ZERO)
  var corner2=world.point(hud.size)
  var box=Rect2(project(corner1),project(corner2)-project(corner1)).abs().intersection(bounds)
  hud.draw_rect(box,Color("fff9db0d"))
  hud.draw_rect(box,Color("fffae2ad"),false,1.45,true)
  for p in [box.position,box.end,Vector2(box.end.x,box.position.y),Vector2(box.position.x,box.end.y)]:
   var d=(box.get_center()-p).sign()
   line(p,p+Vector2(d.x*8,0),PAPER,2)
   line(p,p+Vector2(0,d.y*8),PAPER,2)
 else:
  var p=project(a.p)
  var fov=atan(tan(deg_to_rad(world.cam.fov)*.5)*hud.size.aspect())
  var forward=Vector2(-sin(game.yaw),-cos(game.yaw))
  var fan=PackedVector2Array([p])
  for j in 25:
   var dir=forward.rotated(lerpf(-fov,fov,j/24.))
   var reach=scale*(23 if a.scope else 14)
   for axis in 2:
    if absf(dir[axis])>.0001:
     var edge=bounds.end[axis] if dir[axis]>0 else bounds.position[axis]
     reach=minf(reach,(edge-p[axis])/dir[axis])
   fan.append(p+dir*reach)
  hud.draw_colored_polygon(fan,Color("fff7b934"))
  line(p,fan[1],Color("fff9d67a"))
  line(p,fan[-1],Color("fff9d67a"))

func revealed(b,team):
 return b.t==team or b.k=="palace" or b.k in game.sim.SITES or (game.world.in_sight(b.p) if team==game.world.sight_team else game.sim.seen(b.p,team))

func draw_units(a):
 var sim=game.sim
 var s=1.16 if expanded else .72
 var sites=[]
 var actors=[]
 var forts=[]
 var heroes=[]
 for b in sim.u.values():
  if b.k=="palace":
   forts.append(b)
   continue
  if b.hp<=0: continue
  if b.k in sim.SITES:
   sites.append(b)
   continue
  if not revealed(b,a.t): continue
  if b.id<Roster.SIZE: heroes.append(b)
  else: actors.append(b)
 hud.draw_texture_rect(game.world.fog_texture,bounds,false,Color(1,1,1,.77))
 view(a)
 for id in [1,5]:
  var owner=sim.u[id]
  if owner.haven_until>sim.clock and (owner.t==a.t or game.world.in_sight(owner.haven)):
   ring(project(owner.haven),scale*sim.Shooter.RADIUS,hud.TEAMS[owner.t],2.)
 var assigned={}
 if a.role==3:
  for unit in sim.u.values():
   if unit.k!="villager" or unit.t!=a.t or unit.hp<=0 or not sim.u.has(unit.job): continue
   assigned[unit.job]=assigned.get(unit.job,0)+1
   if expanded and unit.cargo>0:
    hud.draw_dashed_line(project(unit.p),project(unit.drop),GOLD,2.,5.)
   elif expanded and unit.p.distance_to(sim.u[unit.job].p)>Vale.GATHER_RANGE:
    hud.draw_dashed_line(project(unit.p),project(sim.u[unit.job].p),Color("90f2dfca"),1.5,5.)
 # On compact hero HUDs keep contested objectives and springs prominent.
 # Kings need every gathering target even while commanding in compact mode.
 var simple=not expanded and a.role!=Roster.KING and hud.focused()
 var trees=[]
 for b in sites:
  if simple and not b.rich and b.k!="water": continue
  var p=project(b.p)
  var i=sim.SITES.find(b.k)
  if i==1 and not expanded and not b.rich and not assigned.has(b.id):
   if a.role!=3: continue
   var near=false
   for tree in trees:
    if tree.distance_to(p)<13: near=true
   if near: continue
   trees.append(p)
  var known=assigned.has(b.id) or game.world.in_sight(b.p)
  var empty=known and b.stock==0
  if b.rich:
   disc(p,12*s,INK)
   ring(p,10.5*s,GOLD,1.9)
   if b.claim_end>sim.clock: ring(p,13*s,hud.TEAMS[b.owner],2.)
   if known and Vale.guarded(sim,b): hud.diamond(p.x+8*s,p.y-8*s,4*s,GUARD)
  elif expanded and i!=1:
   disc(p,14,Color("041c2566"))
   ring(p,15,Color(RESOURCE_COLORS[i],.53))
  if empty:
   ring(p,6*s,MUTED,1.5)
   hud.draw_arc(p,6*s,-PI/2,TAU*clampf(1.-(b.ready_at-sim.clock)/Vale.REST,0.,1.)-PI/2,24,WATER,2.)
  else: resource(p,i,s*(.85 if i==1 else 1.))
  if assigned.has(b.id): ring(p,13*s if b.rich else 9*s,Color("70ffed"),2.)
  if expanded and p.distance_to(hud.get_local_mouse_position())<18:
   var caption=Vale.description(sim,b,a.t,assigned.get(b.id,0),known)
   if b.rich and b.k=="water":
    if b.claim_end>sim.clock:
     caption+="   ·   %s %ds"%[Roster.TEAMS[b.owner],ceili(b.claim_end-sim.clock)]
    else: caption+="   ·   +45 capacity, +3 farms"
   tag(p,caption)

 if hover_text!="": hover_distance=0.
 if a.hp>0 and a.role in [0,3] and a.goal.distance_to(a.p)>1. and a.target==-1:
  var destination=project(a.goal)
  hud.draw_dashed_line(project(a.p),destination,Color("ffe6a3dd"),1.7,5.)
  ring(destination,5*s,GOLD,2)
 if a.role==3:
  var crown=sim.crowns[a.t]
  var marked=[]
  for i in range(1,4):
   if game.army!=0 and game.army!=i: continue
   var dest=crown.orders[i]
   if dest in marked: continue
   marked.append(dest)
   var pt=project(dest)
   if crown.guard[i]: ring(pt,7*scale,Color("8be8e6b0"),1.5)
   line(pt,pt+Vector2(0,-14*s),PAPER,2)
   poly(pt,[0,-15,10,-11,0,-8],GOLD,s)
   tag(pt,"Guard" if crown.guard[i] else "Advance")
 var den=project(sim.Dragon.DEN)
 var raid=sim.raid
 var ready=sim.Dragon.awake(sim)
 var fire=sim.Dragon.FIRE if ready else Color("d6ae88")
 var wait=ceili(maxf(0.,raid.opens-sim.clock))
 var status="Veyra   ·   Awake" if ready else "Veyra   ·   %02d:%02d"%[int(wait/60),wait%60]
 if raid.until>sim.clock: status="Scale   ·   "+Roster.TEAMS[raid.owner]
 disc(den,12*s,INK)
 ring(den,12*s,fire,1.6)
 poly(den,[-10,-6,-3,-3,0,-7,3,-3,10,-6,6,2,3,1,0,8,-3,1,-6,2],fire,s)
 if expanded:
  ring(den,sim.Dragon.RADIUS*scale,Color(fire,.42),1.5)
  hud.box(den.x-82,den.y-48,164,24,INK)
  hud.label(den.x,den.y-31,status,15,fire,hud.bold,true)
 tag(den,"Dragon   ·   Hoard and 5 min of team armor")
 var shrine=sim.shrine
 var center=project(shrine.p)
 var color=GOLD if shrine.owner<0 else hud.TEAMS[shrine.owner]
 if shrine.contested: color=Color("ffac61")
 if sim.shrine_open():
  ring(center,sim.SHRINE_RADIUS*scale,color,2.)
  ring(center,sim.SHRINE_RADIUS*scale+sin(sim.clock*4.)*3.,Color(color,.48))
 hud.diamond(center.x,center.y,10*s,INK)
 hud.diamond(center.x,center.y,8*s,color)
 hud.diamond(center.x,center.y,5*s,INK)
 hud.diamond(center.x,center.y,2*s,color)
 tag(center,"Shrine   ·   Hold for 4 seconds")
 if expanded:
  var y=center.y+(-8.5 if shrine.p.y<0 else 8.5)*scale
  var caption_x=center.x-signf(shrine.p.y)*88.
  hud.box(caption_x-101,y-13,202,27,INK)
  hud.label(caption_x,y+5,"Shrine   ·   Two treants",15,color,hud.bold,true)
 for b in actors:
  if b.k=="dragon": continue
  if simple and b.t==a.t and b.k in ["villager","farm","wall"]: continue
  var p=project(b.p)
  var c=hud.TEAMS[b.t]
  if a.role==3 and b.t==a.t and game.army>0 and b.job!=-2 and sim.Kingdoms.group(b.k)==game.army:
   ring(p,6*s,GOLD,1.4)
  if b.k=="farm":
   disc(p,8*s,INK)
   ring(p,7*s,c,1.5)
   for dx in [-3,0,3]:
    line(p+Vector2(dx,3)*s,p+Vector2(dx,-3)*s,GOLD,1.6)
   tag(p,"Farm   ·   %d grain   ·   %d assigned"%[b.crop,assigned.get(b.id,0)])
   continue
  if b.k=="siege" and (b.job==-2 or sim.Fort.bonus_percent(b,sim.clock)>0):
   hud.diamond(p.x,p.y,10*s,INK)
   hud.diamond(p.x,p.y,8*s,GOLD)
   hud.diamond(p.x,p.y,6*s,c)
   var bonus=sim.Fort.bonus_percent(b,sim.clock)
   var name="Royal siege" if b.job==-2 else "Siege"
   tag(p,name+"   ·   %d / %d HP"%[ceili(b.hp),b.cap]+("   ·   Next keep hit +%d%%"%bonus if bonus else ""))
   continue
  if b.k in sim.BASES:
   hud.box(p.x-5*s,p.y-5*s,10*s,10*s,INK)
   hud.box(p.x-3*s,p.y-3*s,6*s,6*s,c)
  elif b.t==2:
   hud.diamond(p.x,p.y,4.5*s,INK)
   hud.diamond(p.x,p.y,3*s,GUARD)
  elif b.k=="wall":
   disc(p,1.7*scale,Color("313643"))
   ring(p,1.7*scale,c)
  else:
   var r=4.2 if b.k=="siege" else 2.6
   disc(p,(r+1)*s,INK)
   disc(p,r*s,c)
  if b.has("camp"):
   tag(p,sim.Guardians.NAMES[b.kind]+"   ·   %d/%d HP"%[ceili(b.hp),b.cap])
   continue
  tag(p,sim.Kingdoms.name_of(b.k,sim.crowns[b.t].race) if b.t<2 and b.job!=-2 else b.k.capitalize())
 for b in forts:
  var p=project(b.p)
  if expanded:
   var name_pos=p+Vector2(0,-scale*8.4)
   hud.box(name_pos.x-48,name_pos.y-12,96,24,Color("07151ccd"))
   hud.label(name_pos.x,name_pos.y+5,["T I D E","E M B E R"][b.t],14,hud.TEAMS[b.t],hud.bold,true)
  if b.hp>0:
   castle(p,hud.TEAMS[b.t],s if expanded else .88)
   if b.hit>0: ring(p,14*s,Color.WHITE,2)
  else:
   for j in [-1,1]: line(p+Vector2(-6,j*6),p+Vector2(6,-j*6),Color("ffc6a1"),3.)
  tag(p,Roster.TEAMS[b.t]+(" palace" if b.hp>0 else " ruins"))
 for b in heroes:
  if b.id==a.id: continue
  var p=project(b.p)
  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t: ring(p,10*s,GOLD,2.)
  champion(p,hud.TEAMS[b.t],b.role,s if expanded else .96)
  tag(p,Roster.TEAMS[b.t]+" "+hud.role_names[b.role])
 if a.hp>0:
  var p=project(a.p)
  var angle=a.face if a.role in [0,3] else game.yaw+PI
  var dir=Vector2(sin(angle),cos(angle))
  var side=dir.orthogonal()
  ring(p,(12.+sin(game.elapsed*4)*1.35)*s,Color("fff7c9ed"),1.8)
  disc(p,10*s,INK)
  for layer in 2:
   var k=1.4 if layer==0 else 1.1
   hud.draw_colored_polygon(PackedVector2Array([p+dir*10*s*k,p+(-dir*6+side*6)*s*k,p-dir*3*s*k,p+(-dir*6-side*6)*s*k]),INK if layer==0 else Color.WHITE)
  tag(p,"You")
 if game.marker>0:
  ring(project(game.last_target),6+game.marker*14,GOLD,2.)

func rally_flags(a):
 var sim=game.sim
 for caller in sim.rallies[a.t]:
  var order=sim.rallies[a.t][caller]
  var left=order.ends-sim.clock
  if left<=0: continue
  var p=project(order.p)
  var s=1. if expanded else .62
  if expanded and water_view:
   for site in springs():
    if order.p.distance_to(site.p)<4.:
     p.y-=22
     break
  var pulse=fmod(left,1.)
  var color=GOLD if caller==a.id else hud.TEAMS[a.t]
  ring(p,(10+12*(1.-pulse))*s,Color(color,pulse),2.)
  disc(p,5*s,INK)
  disc(p,3*s,color)
  var tip=p+Vector2.UP*26*s
  line(p,tip,INK,5*s)
  line(p,tip,color,2*s)
  poly(tip,[-1,-1,22,5,-1,15],INK,s)
  poly(tip,[1,1,17,5,1,12],color,s)
  if not expanded: continue
  if order.helper>=0:
   var b=sim.u[order.helper]
   var start=project(b.p)
   var dir=start.direction_to(p)
   for i in range(12,int(start.distance_to(p))-8,12):
    line(start+dir*i,start+dir*(i+6),Color(color,.78),2)
  var txt=hud.role_names[Roster.role(caller)]+"   ·   %ds"%ceili(left)
  var x=clampf(p.x,bounds.position.x+73,bounds.end.x-73)
  var y=p.y-54 if p.y>bounds.position.y+60 else p.y+13
  hud.box(x-71,y,142,25,INK)
  hud.label(x,y+18,txt,15,color,hud.bold,true)

func draw_legend(a):
 var x=bounds.end.x+28
 var y=bounds.position.y
 hud.label(x,y+17,"BANNERS",14,GOLD,hud.bold)
 for i in 2:
  var c=hud.TEAMS[i]
  castle(Vector2(x+13,y+50+i*38),c,1.12)
  hud.label(x+39,y+56+i*38,Roster.TEAMS[i]+("  ·  Your team" if a.t==i else "  ·  Enemy"),17,c,hud.bold)
 hud.label(x,y+136,"UNITS",14,GOLD,hud.bold)
 for i in 4:
  champion(Vector2(x+13,y+167+32*i),hud.TEAMS[a.t],i,1.32)
  hud.label(x+39,y+173+32*i,hud.role_names[i],17,PAPER)
 hud.diamond(x+13,y+295,6,GUARD)
 hud.label(x+39,y+301,"Guardian",17,PAPER)
 hud.box(x+8,y+322,10,10,hud.TEAMS[a.t])
 disc(Vector2(x+125,y+327),5,hud.TEAMS[a.t])
 hud.label(x+29,y+333,"Building",16,PAPER)
 hud.label(x+140,y+333,"Troop",16,PAPER)
 hud.label(x,y+378,"RESOURCES",14,GOLD,hud.bold)
 for i in 4:
  resource(Vector2(x+13,y+405+i*32),i,1.35)
  hud.label(x+39,y+411+i*32,Vale.RESOURCES[i],17,PAPER)
 ring(Vector2(x+13,y+533),10,GOLD,2)
 hud.label(x+39,y+539,"Rich site   +6 yield",16,GOLD)
 hud.diamond(x+13,y+562,6,GUARD)
 hud.label(x+39,y+568,"Clear guards first",15,MUTED)

# Water overlay shares projection, fog and controls with the battlefield.
var water_view=false

func switch_rect():
 return Rect2(panel.end.x-274,panel.position.y+18,136,37)

func spring_row(i):
 return Rect2(bounds.end.x+15,bounds.position.y+207+76*i,238,69)

func springs():
 var out=[]
 for b in hud.game.sim.u.values():
  if b.k=="water" and b.rich and b.hp>0: out.append(b)
 out.sort_custom(func(a,b): return a.p.y<b.p.y)
 return out

func spring_label(p):
 return Rect2(p.x+(49 if p.x>bounds.get_center().x else -188),p.y-16,139,32)

func spring_at(cursor):
 if not expanded or not water_view: return null
 var sites=springs()
 for i in sites.size():
  var p=project(sites[i].p)
  if spring_row(i).has_point(cursor) or p.distance_to(cursor)<=20 or spring_label(p).has_point(cursor): return sites[i]
 return null

func water_layer(a):
 var sim=game.sim
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var x=bounds.end.x+15
 var y=bounds.position.y
 var cursor=hud.get_local_mouse_position()
 hud.draw_texture_rect(game.world.fog_texture,bounds,false,Color(1,1,1,.74))
 hud.draw_rect(bounds,Color("02182762"))
 view(a)
 var workers={}
 var fields=[]
 var heroes=[]
 for b in sim.u.values():
  if b.hp<=0: continue
  if b.t==a.t and b.k=="villager":
   workers[b.job]=workers.get(b.job,0)+1
   var site=sim.u.get(b.job)
   if b.cargo>0:
    hud.draw_dashed_line(project(b.p),project(b.drop),GOLD,2.,5.)
    disc(project(b.p),4,GOLD)
   elif site and site.k in ["water","farm"]:
    hud.draw_dashed_line(project(b.p),project(site.p),Color(WATER,.68),1.5,5.)
    disc(project(b.p),3,PAPER)
  if b.k=="water" and not b.rich:
   var p=project(b.p)
   resource(p,3,1.7)
   tag(p,Vale.description(sim,b,a.t,0,game.world.in_sight(b.p)))
  if b.k=="palace": castle(project(b.p),hud.TEAMS[b.t],1.35)
  if b.k=="farm" and revealed(b,a.t): fields.append(b)
  if b.id<Roster.SIZE and revealed(b,a.t): heroes.append(b)
 for field in fields:
  var p=project(field.p)
  disc(p,10,INK)
  ring(p,9,hud.TEAMS[field.t],2)
  hud.wheat(p,GOLD,.65)
  tag(p,"Farm   ·   %d grain"%field.crop)
 for hero in heroes:
  champion(project(hero.p),hud.TEAMS[hero.t],hero.role,1.18)
  if hero.id==a.id: ring(project(hero.p),12,PAPER,1.5)

 hud.gradient(Rect2(x,y,238,148),Color("183849"),INK)
 hud.label(x+15,y+27,"WATER SUPPLY",14,WATER,hud.bold)
 hud.label(x+15,y+62,"%d"%sim.banks[a.t][3],28,PAPER,hud.bold)
 hud.label(x+118,y+60,"%d / 4 held"%town.claims,16,WATER,hud.bold)
 hud.label(x+15,y+88,"Residents   %d / %d"%[n,sim.Pop.capacity(sim,a.t)],16,PAPER,hud.bold)
 hud.label(x+15,y+112,"Irrigation   %d plots"%sim.Pop.plots(town),15,MUTED)
 hud.label(x+15,y+135,"3 water per resident",15,MUTED)
 hud.label(x+4,y+181,"RICH SPRINGS",14,GOLD,hud.bold)
 var sites=springs()
 var active=spring_at(cursor)
 for i in sites.size():
  var b=sites[i]
  var p=project(b.p)
  var r=spring_row(i)
  var selected=b==active
  var held=b.claim_end>sim.clock
  var tone=hud.TEAMS[b.owner] if held else WATER
  var letter="ABCD"[i]
  var known=game.world.in_sight(b.p)
  var status="Out of sight"
  if known:
   status="Guarded" if Vale.guarded(sim,b) else "Available"
   if b.stock==0: status="Refill in %ds"%ceili(maxf(0.,b.ready_at-sim.clock))
  if held: status=("Ours" if b.owner==a.t else "Enemy")+"   ·   %ds"%ceili(b.claim_end-sim.clock)
  var name=("North" if b.p.y<0 else "South")+("west" if b.p.x<0 else "east")
  hud.box(x,r.position.y,238,69,Color("23455a") if selected else hud.PANEL)
  hud.box(x,r.position.y,3,69,tone)
  hud.label(x+27,r.position.y+41,letter,21,tone,hud.bold,true)
  hud.label(x+53,r.position.y+25,name,17,PAPER,hud.bold)
  hud.label(x+53,r.position.y+49,status,15,tone,hud.bold)
  if workers.has(b.id): hud.label(x+212,r.position.y+26,"×%d"%workers[b.id],14,GOLD,hud.bold,true)
  if held: hud.bar(x+4,r.end.y-3,234,3,(b.claim_end-sim.clock)/sim.Fort.LEASE,tone)
  var direction=signf(b.p.x)
  var tip=p+Vector2(49*direction,0)
  line(p,tip,tone,2)
  var left=spring_label(p).position.x
  hud.box(left,p.y-16,139,32,INK)
  hud.label(left+69,p.y+5,status,15,tone,hud.bold,true)
  disc(p,32,Color(tone,.16))
  disc(p,20,INK)
  ring(p,20,tone,2.5)
  hud.label(p.x,p.y+7,letter,20,PAPER,hud.bold,true)
  if selected:
   ring(p,26,GOLD,2.)
   hud.draw_rect(r,GOLD,false,1.5)
   hover_text=Vale.description(sim,b,a.t,workers.get(b.id,0),known)
 hud.label(x+4,y+536,"+45 capacity and +3 plots",15,WATER,hud.bold)
 hud.label(x+4,y+559,"per captured spring",15,MUTED)
 var action="Shift+Q   Clear and gather" if a.role==3 else "Hover and press Z to rally"
 hud.label(x+4,y+586,"Hover a spring for details" if game.tutorial_paused() else action,15,GOLD,hud.bold)


func draw():
 game=hud.game
 layout()
 var a=game.sim.u[game.me]
 hover_text=""
 hover_distance=INF
 var x=panel.position.x
 var y=panel.position.y
 if expanded: hud.box(0,0,hud.size.x,hud.size.y,Color("03101ebd"))
 hud.frame(x,y,panel.size.x,panel.size.y)
 if expanded: hud.label(x+24,y+44,"The Sundered Vale",31,PAPER,hud.title)
 else:
  hud.glyph("map",x+24,y+21,GOLD,.91)
  for i in 4: resource(Vector2(x+86+34*i,y+21),i,1.22)
  hud.explain(Rect2(x,y,338,42),"Tactical map   ·   M","Gold, timber, stone and water. Open the map for its full legend. L shows water supply.")
 var key=panel.end.x-(118 if expanded else 93)
 var top=y+(22 if expanded else 9)
 hud.box(key,top,25,23,Color("35434a"))
 hud.label(key+12,top+17,"M",15,GOLD,hud.bold,true)
 if expanded: hud.label(key+32,top+17,"Close",14,MUTED,hud.bold)
 else: hud.glyph("expand",key+60,top+11,MUTED,.85)
 hud.draw_texture_rect(terrain,bounds,false)
 if expanded:
  for i in range(1,6):
   var t=i/6.
   line(bounds.position+Vector2(bounds.size.x*t,0),bounds.end-Vector2(bounds.size.x*(1.-t),0),Color("fcf3d323"))
  for i in range(1,4):
   var t=i/4.
   line(bounds.position+Vector2(0,bounds.size.y*t),bounds.end-Vector2(0,bounds.size.y*(1.-t)),Color("fcf3d323"))
 if expanded and water_view: water_layer(a)
 else: draw_units(a)
 rally_flags(a)
 if not expanded or not water_view: hud.RescueHUD.map_icons(self,a)
 hud.draw_rect(bounds,Color("ffdf9975"),false,1.)
 var north=bounds.position+Vector2(16,16)
 hud.label(north.x,north.y+2,"N",12,PAPER,hud.bold,true)
 poly(north,[-4,15,0,5,4,15,0,13],PAPER)
 if expanded:
  if not water_view: draw_legend(a)
  var switch=switch_rect()
  var hover=switch.has_point(hud.get_local_mouse_position())
  hud.draw_rect(switch,Color("24475a") if hover else hud.PANEL)
  hud.draw_rect(switch,WATER if water_view else hud.LINE,false,1.)
  hud.keycap(switch.position.x+8,switch.position.y+7,"L",WATER)
  hud.label(switch.position.x+42,switch.position.y+24,"Battlefield" if water_view else "Water",16,PAPER,hud.bold)
  var f=game.sim.crowns[a.t].fort
  var details="%d active sites   ·   Warrior + Wizard levels   %d/%d"%[f.held,game.sim.Fort.levels(game.sim,a.t),game.sim.Fort.LEVELS]
  if f.ready: details="Siege the keep or breach the gate, guards and King"
  if water_view: details="Water sources   /   "+("Click a spring row to inspect" if a.role==3 else "Select a spring and rally your team")
  if game.tutorial_paused():
   details="The gold ring marks your nearest spring" if water_view else "The gold ring marks the enemy keep"
  var summary=hover_text if hover_text!="" else details
  if a.hp<=0: summary="Return in %ds    ·    "%ceili(a.respawn)+summary
  var font_size=16
  while font_size>12 and hud.bold.get_string_size(summary,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>panel.size.x-660: font_size-=1
  hud.label(x+368,y+44,summary,font_size,GOLD if hover_text!="" else MUTED,hud.bold)
  if game.tutorial_paused(): return
  var hint=["Click to move",
   "Mouse look resumes when you close the map","Mouse look resumes when you close the map","Q gather   ·   Shift+Q one / raid   ·   G auto   ·   E march"][a.role]
  var rally="Z / V   Rally here"
  if a.call_ready>game.sim.clock: rally="Rally in %ds"%ceili(a.call_ready-game.sim.clock)
  if a.hp<=0: rally="Rally unavailable"
  hud.label(x+24,panel.end.y-24,rally,17,GOLD,hud.bold)
  hud.label(x+198,panel.end.y-24,hint,16,MUTED)
  hud.label(panel.end.x-24-311,panel.end.y-24,"Trails  +12%     /     River  −38%",16,MUTED)
